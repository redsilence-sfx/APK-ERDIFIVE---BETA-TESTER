import { supabase } from '../../config/supabase.js';
import { AppError, calcPackageExpiry } from '../../utils/errors.js';
import { disconnectUserPersonalSenders } from '../baileys/baileysManager.js';

function parseRangeDays(range) {
  if (range === '30d') return 30;
  if (range === '15d') return 15;
  return 7;
}

function buildDailySeries(jobs, days) {
  const buckets = new Map();
  const now = new Date();
  for (let i = days - 1; i >= 0; i -= 1) {
    const d = new Date(now.getTime() - i * 24 * 60 * 60 * 1000);
    const key = d.toISOString().slice(0, 10);
    buckets.set(key, 0);
  }
  for (const job of jobs || []) {
    const key = String(job.created_at || '').slice(0, 10);
    if (buckets.has(key)) {
      buckets.set(key, buckets.get(key) + (job.sent_count || 0));
    }
  }
  return [...buckets.entries()].map(([date, count]) => ({ date, count }));
}

export async function getOwnerOverview() {
  const [usersRes, sendersRes, annRes, jobsRes] = await Promise.all([
    supabase.from('users').select('id, role, account_status'),
    supabase.from('wa_senders').select('id, scope, status, label, phone_number, last_connected_at'),
    supabase
      .from('announcements')
      .select('*')
      .eq('is_active', true)
      .order('created_at', { ascending: false })
      .limit(1),
    supabase.from('message_jobs').select('id, sent_count, status, created_at').gte(
      'created_at',
      new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString()
    ),
  ]);

  if (usersRes.error) throw usersRes.error;
  if (sendersRes.error) throw sendersRes.error;
  if (annRes.error) throw annRes.error;
  if (jobsRes.error) throw jobsRes.error;

  const buyers = (usersRes.data || []).filter((u) => u.role === 'buyer');
  const senders = sendersRes.data || [];
  const ownerSenders = senders.filter((s) => s.scope === 'owner_only');
  const globalSenders = senders.filter((s) => s.scope === 'global');
  const personalSenders = senders.filter((s) => s.scope === 'personal');
  const todayJobs = jobsRes.data || [];

  return {
    users: {
      total_buyers: buyers.length,
      active: buyers.filter((u) => u.account_status === 'active').length,
      expired: buyers.filter((u) => u.account_status === 'expired').length,
      blacklisted: buyers.filter((u) => u.account_status === 'blacklisted').length,
    },
    senders: {
      owner_only_total: ownerSenders.length,
      owner_only_connected: ownerSenders.filter((s) => s.status === 'connected').length,
      global_total: globalSenders.length,
      global_connected: globalSenders.filter((s) => s.status === 'connected').length,
      personal_total: personalSenders.length,
      personal_connected: personalSenders.filter((s) => s.status === 'connected').length,
      total_online: senders.filter((s) => s.status === 'connected').length,
    },
    today_messages_sent: todayJobs.reduce((acc, j) => acc + (j.sent_count || 0), 0),
    active_announcement: annRes.data?.[0] || null,
  };
}

export async function getOwnerStats(range = '7d') {
  const days = parseRangeDays(range);
  const sinceIso = new Date(Date.now() - days * 24 * 60 * 60 * 1000).toISOString();

  const [overview, jobsRes] = await Promise.all([
    getOwnerOverview(),
    supabase
      .from('message_jobs')
      .select('id, repeat_count, sent_count, status, created_at')
      .gte('created_at', sinceIso)
      .order('created_at', { ascending: true }),
  ]);

  if (jobsRes.error) throw jobsRes.error;

  const jobs = jobsRes.data || [];
  const totalJobs = jobs.length;
  const completedJobs = jobs.filter((j) => j.status === 'completed').length;
  const totalMessagesSent = jobs.reduce((acc, j) => acc + (j.sent_count || 0), 0);
  const successRate = totalJobs === 0 ? 100 : Math.round((completedJobs / totalJobs) * 100);

  const totalBuyers = overview.users.total_buyers;
  const activeRatio = totalBuyers === 0 ? 100 : Math.round((overview.users.active / totalBuyers) * 100);
  const globalRatio =
    overview.senders.global_total === 0
      ? 0
      : Math.round((overview.senders.global_connected / overview.senders.global_total) * 100);

  return {
    range: `${days}d`,
    users: overview.users,
    senders: overview.senders,
    totals: {
      total_jobs: totalJobs,
      total_messages_sent: totalMessagesSent,
      success_rate: successRate,
      active_buyer_ratio: activeRatio,
      global_sender_ratio: globalRatio,
    },
    daily_series: buildDailySeries(jobs, days),
  };
}

export async function listBuyers({ status = 'all', q = '' }) {
  let query = supabase
    .from('users')
    .select('id, username, role, package_type, account_status, bound_device_id, bound_device_name, expired_at, last_login_at, blacklisted_at, blacklist_reason, created_at')
    .eq('role', 'buyer')
    .order('created_at', { ascending: false });

  if (['active', 'expired', 'blacklisted'].includes(status)) {
    query = query.eq('account_status', status);
  }
  if (q && q.trim()) {
    query = query.ilike('username', `%${q.trim().replace(/^@/, '')}%`);
  }

  const { data, error } = await query.limit(100);
  if (error) throw error;
  return data || [];
}

export async function blacklistBuyer(userId, reason = 'MANUAL_OWNER_BLACKLIST') {
  const { data: user, error: findErr } = await supabase
    .from('users')
    .select('*')
    .eq('id', userId)
    .maybeSingle();

  if (findErr) throw findErr;
  if (!user) throw new AppError(404, 'ERR_NOT_FOUND', 'User tidak ditemukan.');
  if (user.role === 'owner') {
    throw new AppError(400, 'ERR_VALIDATION', 'Akun Owner tidak dapat di-blacklist.');
  }

  const nowIso = new Date().toISOString();
  const { data: updated, error: updErr } = await supabase
    .from('users')
    .update({
      account_status: 'blacklisted',
      token_version: user.token_version + 1,
      blacklisted_at: nowIso,
      blacklist_reason: String(reason || 'MANUAL_OWNER_BLACKLIST').slice(0, 300),
    })
    .eq('id', userId)
    .select('id, username, account_status, blacklisted_at, blacklist_reason')
    .single();

  if (updErr) throw updErr;

  if (user.bound_device_id) {
    const { data: existing } = await supabase
      .from('blacklisted_devices')
      .select('id')
      .eq('device_id', user.bound_device_id)
      .eq('is_active', true)
      .maybeSingle();

    if (!existing) {
      await supabase.from('blacklisted_devices').insert({
        device_id: user.bound_device_id,
        user_id: user.id,
        reason: String(reason || 'MANUAL_OWNER_BLACKLIST').slice(0, 300),
        is_active: true,
      });
    }
  }

  await disconnectUserPersonalSenders(user.id, 'USER_BLACKLISTED_BY_OWNER');
  return updated;
}

export async function unblacklistBuyer(userId, { packageType = '1minggu', resetDevice = false }) {
  if (!['1minggu', '1bulan'].includes(packageType)) {
    throw new AppError(400, 'ERR_VALIDATION', 'package_type wajib 1minggu atau 1bulan.');
  }

  const { data: user, error: findErr } = await supabase
    .from('users')
    .select('*')
    .eq('id', userId)
    .maybeSingle();

  if (findErr) throw findErr;
  if (!user) throw new AppError(404, 'ERR_NOT_FOUND', 'User tidak ditemukan.');

  const nowIso = new Date().toISOString();
  const newExpiry = calcPackageExpiry(packageType).toISOString();

  const patch = {
    account_status: 'active',
    package_type: packageType,
    expired_at: newExpiry,
    blacklisted_at: null,
    blacklist_reason: null,
    token_version: user.token_version + 1,
  };
  if (resetDevice) {
    patch.bound_device_id = null;
    patch.bound_device_name = null;
  }

  const { data: updated, error: updErr } = await supabase
    .from('users')
    .update(patch)
    .eq('id', userId)
    .select('id, username, package_type, account_status, expired_at, bound_device_id')
    .single();

  if (updErr) throw updErr;

  await supabase
    .from('blacklisted_devices')
    .update({ is_active: false, unblacklisted_at: nowIso })
    .eq('user_id', userId)
    .eq('is_active', true);

  if (user.bound_device_id) {
    await supabase
      .from('blacklisted_devices')
      .update({ is_active: false, unblacklisted_at: nowIso })
      .eq('device_id', user.bound_device_id)
      .eq('is_active', true);
  }

  return updated;
}

export async function listBuyerActivities(limit = 40) {
  const safeLimit = Math.min(100, Math.max(1, Number(limit || 40)));
  const { data, error } = await supabase
    .from('message_jobs')
    .select('id, user_id, sender_scope, target_number, repeat_count, delay_value, delay_unit, sent_count, status, created_at, completed_at, users:user_id(username)')
    .order('created_at', { ascending: false })
    .limit(safeLimit);

  if (error) throw error;
  return (data || []).map((row) => ({
    id: row.id,
    username: row.users?.username || 'unknown',
    sender_scope: row.sender_scope,
    target_number: row.target_number,
    repeat_count: row.repeat_count,
    delay_value: row.delay_value,
    delay_unit: row.delay_unit,
    sent_count: row.sent_count,
    status: row.status,
    created_at: row.created_at,
    completed_at: row.completed_at,
  }));
}

export async function listAnnouncements() {
  const { data, error } = await supabase
    .from('announcements')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(50);

  if (error) throw error;
  return data || [];
}

export async function createAnnouncement(ownerId, { title, body, severity = 'info', is_active = true }) {
  const cleanTitle = String(title || '').trim();
  const cleanBody = String(body || '').trim();

  if (!cleanTitle || !cleanBody) {
    throw new AppError(400, 'ERR_VALIDATION', 'Judul dan isi pengumuman wajib diisi.');
  }
  if (!['info', 'warning', 'error'].includes(severity)) {
    throw new AppError(400, 'ERR_VALIDATION', 'Severity wajib info, warning, atau error.');
  }

  if (is_active) {
    await supabase.from('announcements').update({ is_active: false }).eq('is_active', true);
  }

  const { data, error } = await supabase
    .from('announcements')
    .insert({
      created_by: ownerId,
      title: cleanTitle.slice(0, 120),
      body: cleanBody,
      severity,
      is_active: Boolean(is_active),
    })
    .select('*')
    .single();

  if (error) throw error;
  return data;
}

export async function updateAnnouncement(id, payload) {
  const patch = {};
  if (payload.title !== undefined) patch.title = String(payload.title).trim().slice(0, 120);
  if (payload.body !== undefined) patch.body = String(payload.body).trim();
  if (payload.severity !== undefined) {
    if (!['info', 'warning', 'error'].includes(payload.severity)) {
      throw new AppError(400, 'ERR_VALIDATION', 'Severity wajib info, warning, atau error.');
    }
    patch.severity = payload.severity;
  }
  if (payload.is_active !== undefined) patch.is_active = Boolean(payload.is_active);

  if (patch.is_active === true) {
    await supabase.from('announcements').update({ is_active: false }).eq('is_active', true).neq('id', id);
  }

  const { data, error } = await supabase
    .from('announcements')
    .update(patch)
    .eq('id', id)
    .select('*')
    .maybeSingle();

  if (error) throw error;
  if (!data) throw new AppError(404, 'ERR_NOT_FOUND', 'Pengumuman tidak ditemukan.');
  return data;
}
