import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { supabase } from '../config/supabase.js';
import { AppError } from '../utils/errors.js';

export async function requireActiveAuth(req, _res, next) {
  try {
    const authHeader = req.headers.authorization || '';
    if (!authHeader.startsWith('Bearer ')) {
      throw new AppError(401, 'ERR_SESSION_REVOKED', 'Token autentikasi tidak ditemukan');
    }

    const token = authHeader.slice(7).trim();
    let payload;
    try {
      payload = jwt.verify(token, env.jwtSecret);
    } catch {
      throw new AppError(401, 'ERR_SESSION_REVOKED', 'Sesi tidak valid atau sudah kadaluarsa');
    }

    const { data: user, error } = await supabase
      .from('users')
      .select('*')
      .eq('id', payload.sub)
      .maybeSingle();

    if (error) throw error;
    if (!user) {
      throw new AppError(401, 'ERR_SESSION_REVOKED', 'Akun tidak ditemukan');
    }

    if (user.token_version !== payload.tv) {
      throw new AppError(401, 'ERR_SESSION_REVOKED', 'Sesi Anda telah dicabut, silakan login kembali');
    }

    if (user.account_status === 'blacklisted') {
      throw new AppError(403, 'ERR_ACCOUNT_BLACKLISTED', 'Akun Anda diblokir permanen. Hubungi Owner.');
    }

    if (user.role === 'buyer') {
      const isExpired =
        user.account_status === 'expired' ||
        (user.expired_at && Date.now() >= new Date(user.expired_at).getTime());

      if (isExpired) {
        if (user.account_status !== 'expired') {
          await supabase
            .from('users')
            .update({
              account_status: 'expired',
              token_version: user.token_version + 1,
            })
            .eq('id', user.id);
        }
        throw new AppError(401, 'ERR_ACCOUNT_EXPIRED', 'Masa aktif paket Anda telah habis.');
      }

      const deviceId = String(req.headers['x-device-id'] || '').trim();
      if (!deviceId || user.bound_device_id !== deviceId) {
        throw new AppError(403, 'ERR_DEVICE_MISMATCH', 'Akun ini sudah terkunci di perangkat lain.');
      }
    }

    req.user = user;
    next();
  } catch (err) {
    next(err);
  }
}
