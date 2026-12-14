import { Router } from 'express';
import { supabase } from '../../config/supabase.js';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { AppError, normalizePhone } from '../../utils/errors.js';
import { getSession } from '../baileys/sessionRegistry.js';
import { GREETING_PRESETS } from './greetingPresets.js';
import { dispatchGreetingJob } from './messageWorker.js';

export const messageRouter = Router();
messageRouter.use(requireActiveAuth);

messageRouter.get('/presets', (_req, res) => {
  res.json({ ok: true, presets: GREETING_PRESETS });
});

messageRouter.get('/history', async (req, res, next) => {
  try {
    const limit = Math.min(100, Math.max(1, Number(req.query.limit || 30)));
    const { data, error } = await supabase
      .from('message_jobs')
      .select('id, sender_id, sender_scope, target_number, greeting_preset, greeting_text, repeat_count, delay_value, delay_unit, sent_count, status, error_detail, created_at, completed_at')
      .eq('user_id', req.user.id)
      .order('created_at', { ascending: false })
      .limit(limit);

    if (error) throw error;
    res.json({ ok: true, history: data || [] });
  } catch (err) {
    next(err);
  }
});

messageRouter.post('/send', async (req, res, next) => {
  try {
    const {
      sender_id,
      target_number,
      greeting_preset = null,
      greeting_text,
      repeat_count,
      delay_value,
      delay_unit,
    } = req.body || {};

    const cleanTarget = normalizePhone(target_number);
    const cleanText = String(greeting_text || '').trim();
    const repeat = Number(repeat_count);
    const delayVal = Number(delay_value);
    const unit = String(delay_unit || 'seconds').trim();

    if (!sender_id) {
      throw new AppError(400, 'ERR_VALIDATION', 'Sender wajib dipilih.');
    }
    if (!cleanTarget || cleanTarget.length < 9 || cleanTarget.length > 20) {
      throw new AppError(400, 'ERR_VALIDATION', 'Nomor target WhatsApp tidak valid.');
    }
    if (!cleanText || cleanText.length > 1000) {
      throw new AppError(400, 'ERR_VALIDATION', 'Teks pesan salam wajib diisi (maks 1000 karakter).');
    }
    if (!Number.isInteger(repeat) || repeat < 1 || repeat > 4) {
      throw new AppError(400, 'ERR_VALIDATION', 'Jumlah pesan wajib bilangan bulat antara 1 sampai 4.');
    }
    if (!Number.isInteger(delayVal) || delayVal < 1 || delayVal > 3600) {
      throw new AppError(400, 'ERR_VALIDATION', 'Durasi jeda wajib angka bulat minimal 1.');
    }
    if (!['seconds', 'minutes'].includes(unit)) {
      throw new AppError(400, 'ERR_VALIDATION', 'Satuan durasi hanya seconds atau minutes.');
    }

    const { data: sender, error: senderErr } = await supabase
      .from('wa_senders')
      .select('*')
      .eq('id', sender_id)
      .maybeSingle();

    if (senderErr) throw senderErr;
    if (!sender) {
      throw new AppError(404, 'ERR_NOT_FOUND', 'Sender tidak ditemukan.');
    }

    if (req.user.role !== 'owner') {
      const allowed =
        sender.scope === 'global' ||
        (sender.scope === 'personal' && sender.owner_user_id === req.user.id);
      if (!allowed) {
        throw new AppError(403, 'ERR_FORBIDDEN_OWNER_ONLY', 'Anda tidak berhak menggunakan sender ini.');
      }
    }

    const liveSession = getSession(sender.session_id);
    if (sender.status !== 'connected' || !liveSession || liveSession.status !== 'connected') {
      throw new AppError(400, 'ERR_SENDER_OFFLINE', 'Sender belum terhubung. Hubungkan sender terlebih dahulu.');
    }

    const { data: job, error: insertErr } = await supabase
      .from('message_jobs')
      .insert({
        user_id: req.user.id,
        sender_id: sender.id,
        sender_scope: sender.scope,
        target_number: cleanTarget,
        greeting_preset: greeting_preset ? String(greeting_preset).slice(0, 40) : null,
        greeting_text: cleanText,
        repeat_count: repeat,
        delay_value: delayVal,
        delay_unit: unit,
        status: 'queued',
      })
      .select('*')
      .single();

    if (insertErr) throw insertErr;

    // ponytail: in-process async dispatch, move to BullMQ only if volume exceeds single-node capacity
    dispatchGreetingJob(job, sender).catch((err) => {
      console.error('[messageWorker] Uncaught dispatch error:', err.message);
    });

    res.json({
      ok: true,
      message: 'Pengiriman pesan salam berhasil dijadwalkan.',
      job,
    });
  } catch (err) {
    next(err);
  }
});
