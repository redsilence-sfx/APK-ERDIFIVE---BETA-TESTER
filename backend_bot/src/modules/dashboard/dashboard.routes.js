import { Router } from 'express';
import { supabase } from '../../config/supabase.js';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { formatUserProfile } from '../auth/auth.service.js';

export const dashboardRouter = Router();
dashboardRouter.use(requireActiveAuth);

dashboardRouter.get('/dashboard/home', async (req, res, next) => {
  try {
    const range = req.query.range === '30d' ? 30 : req.query.range === '15d' ? 15 : 7;
    const sinceIso = new Date(Date.now() - range * 24 * 60 * 60 * 1000).toISOString();

    let senderQuery = supabase
      .from('wa_senders')
      .select('id, scope, status');

    if (req.user.role !== 'owner') {
      senderQuery = senderQuery.or(`scope.eq.global,and(scope.eq.personal,owner_user_id.eq.${req.user.id})`);
    }

    const [sendersRes, jobsRes, annRes] = await Promise.all([
      senderQuery,
      supabase
        .from('message_jobs')
        .select('id, target_number, sender_scope, repeat_count, delay_value, delay_unit, sent_count, status, created_at')
        .eq('user_id', req.user.id)
        .gte('created_at', sinceIso)
        .order('created_at', { ascending: false }),
      supabase
        .from('announcements')
        .select('*')
        .eq('is_active', true)
        .order('created_at', { ascending: false })
        .limit(1),
    ]);

    if (sendersRes.error) throw sendersRes.error;
    if (jobsRes.error) throw jobsRes.error;
    if (annRes.error) throw annRes.error;

    const senders = sendersRes.data || [];
    const jobs = jobsRes.data || [];

    const buckets = new Map();
    const now = new Date();
    for (let i = range - 1; i >= 0; i -= 1) {
      const key = new Date(now.getTime() - i * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
      buckets.set(key, 0);
    }
    for (const j of jobs) {
      const key = String(j.created_at || '').slice(0, 10);
      if (buckets.has(key)) {
        buckets.set(key, buckets.get(key) + (j.sent_count || 0));
      }
    }

    res.json({
      ok: true,
      user: formatUserProfile(req.user),
      senders_total: senders.length,
      senders_active: senders.filter((s) => s.status === 'connected').length,
      range: `${range}d`,
      chart: [...buckets.entries()].map(([date, count]) => ({ date, count })),
      recent_jobs: jobs.slice(0, 10),
      active_announcement: annRes.data?.[0] || null,
    });
  } catch (err) {
    next(err);
  }
});

dashboardRouter.get('/announcements/active', async (_req, res, next) => {
  try {
    const { data, error } = await supabase
      .from('announcements')
      .select('*')
      .eq('is_active', true)
      .order('created_at', { ascending: false })
      .limit(1);

    if (error) throw error;
    res.json({ ok: true, announcement: data?.[0] || null });
  } catch (err) {
    next(err);
  }
});
