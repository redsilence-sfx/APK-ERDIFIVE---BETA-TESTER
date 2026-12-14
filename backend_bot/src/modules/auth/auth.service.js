import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { env } from '../../config/env.js';
import { supabase } from '../../config/supabase.js';
import { AppError, normalizeUsername } from '../../utils/errors.js';

async function blacklistDevice(deviceId, userId, reason) {
  if (!deviceId) return;
  const { data: existing } = await supabase
    .from('blacklisted_devices')
    .select('id')
    .eq('device_id', deviceId)
    .eq('is_active', true)
    .maybeSingle();

  if (!existing) {
    await supabase.from('blacklisted_devices').insert({
      device_id: deviceId,
      user_id: userId,
      reason,
      is_active: true,
    });
  }
}

export function formatUserProfile(user) {
  const remainingSeconds =
    user.role === 'owner' || !user.expired_at
      ? null
      : Math.max(0, Math.floor((new Date(user.expired_at).getTime() - Date.now()) / 1000));

  return {
    id: user.id,
    username: user.username,
    role: user.role,
    package_type: user.package_type,
    account_status: user.account_status,
    bound_device_id: user.bound_device_id,
    bound_device_name: user.bound_device_name,
    token_version: user.token_version,
    expired_at: user.expired_at,
    remaining_seconds: remainingSeconds,
    last_login_at: user.last_login_at,
  };
}

export async function login({ username: rawUsername, password, deviceId, deviceName }) {
  const username = normalizeUsername(rawUsername);
  const cleanDeviceId = String(deviceId || '').trim();
  const cleanDeviceName = String(deviceName || '').trim().slice(0, 120) || null;

  if (!username || !password || !cleanDeviceId) {
    throw new AppError(400, 'ERR_VALIDATION', 'Username, password, dan device_id wajib diisi.');
  }

  const { data: blockedDevice, error: blErr } = await supabase
    .from('blacklisted_devices')
    .select('id, reason')
    .eq('device_id', cleanDeviceId)
    .eq('is_active', true)
    .maybeSingle();

  if (blErr) throw blErr;
  if (blockedDevice) {
    throw new AppError(403, 'ERR_DEVICE_BLACKLISTED', 'Perangkat ini diblokir permanen. Hubungi Owner.');
  }

  const { data: user, error: userErr } = await supabase
    .from('users')
    .select('*')
    .eq('username', username)
    .maybeSingle();

  if (userErr) throw userErr;
  if (!user) {
    throw new AppError(401, 'ERR_INVALID_CREDENTIALS', 'Username atau password salah.');
  }

  const validPwd = await bcrypt.compare(String(password), user.password_hash);
  if (!validPwd) {
    throw new AppError(401, 'ERR_INVALID_CREDENTIALS', 'Username atau password salah.');
  }

  if (user.account_status === 'blacklisted') {
    throw new AppError(403, 'ERR_ACCOUNT_BLACKLISTED', 'Akun ini diblokir permanen. Hubungi Owner.');
  }

  const nowIso = new Date().toISOString();

  if (user.role === 'buyer') {
    const isExpired =
      user.account_status === 'expired' ||
      (user.expired_at && Date.now() >= new Date(user.expired_at).getTime());

    if (isExpired) {
      await supabase
        .from('users')
        .update({
          account_status: 'blacklisted',
          token_version: user.token_version + 1,
          blacklisted_at: nowIso,
          blacklist_reason: 'FORCED_LOGIN_AFTER_EXPIRY',
        })
        .eq('id', user.id);

      await blacklistDevice(cleanDeviceId, user.id, 'FORCED_LOGIN_AFTER_EXPIRY');
      if (user.bound_device_id && user.bound_device_id !== cleanDeviceId) {
        await blacklistDevice(user.bound_device_id, user.id, 'FORCED_LOGIN_AFTER_EXPIRY');
      }

      throw new AppError(
        403,
        'ERR_ACCOUNT_BLACKLISTED',
        'Masa aktif habis dan Anda memaksa login. Akun & perangkat otomatis di-blacklist permanen. Hubungi Owner.'
      );
    }

    if (!user.bound_device_id) {
      const { data: updated, error: bindErr } = await supabase
        .from('users')
        .update({
          bound_device_id: cleanDeviceId,
          bound_device_name: cleanDeviceName,
          first_login_at: nowIso,
          last_login_at: nowIso,
        })
        .eq('id', user.id)
        .select('*')
        .single();
      if (bindErr) throw bindErr;
      Object.assign(user, updated);
    } else if (user.bound_device_id === cleanDeviceId) {
      const patch = { last_login_at: nowIso };
      if (cleanDeviceName) patch.bound_device_name = cleanDeviceName;
      const { data: updated, error: updErr } = await supabase
        .from('users')
        .update(patch)
        .eq('id', user.id)
        .select('*')
        .single();
      if (updErr) throw updErr;
      Object.assign(user, updated);
    } else {
      throw new AppError(403, 'ERR_DEVICE_MISMATCH', 'Akun ini sudah terkunci di perangkat lain.');
    }
  } else {
    const { data: updated } = await supabase
      .from('users')
      .update({ last_login_at: nowIso })
      .eq('id', user.id)
      .select('*')
      .single();
    if (updated) Object.assign(user, updated);
  }

  const token = jwt.sign(
    {
      sub: user.id,
      username: user.username,
      role: user.role,
      tv: user.token_version,
      did: cleanDeviceId,
    },
    env.jwtSecret,
    { expiresIn: env.jwtExpiresIn }
  );

  return {
    token,
    user: formatUserProfile(user),
  };
}

export async function logout(user) {
  const { error } = await supabase
    .from('users')
    .update({ token_version: user.token_version + 1 })
    .eq('id', user.id);

  if (error) throw error;
  return { logged_out: true };
}
