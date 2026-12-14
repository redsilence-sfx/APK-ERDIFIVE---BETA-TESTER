import crypto from 'node:crypto';
import { Router } from 'express';
import { supabase } from '../../config/supabase.js';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { AppError, normalizePhone } from '../../utils/errors.js';
import { startSenderSession, stopAndDeleteSenderSession } from './baileysManager.js';

export const senderRouter = Router();
senderRouter.use(requireActiveAuth);

senderRouter.get('/', async (req, res, next) => {
  try {
    let query = supabase
      .from('wa_senders')
      .select('id, owner_user_id, scope, session_id, label, phone_number, status, last_pairing_code, last_connected_at, last_disconnect_reason, created_at')
      .order('created_at', { ascending: false });

    if (req.user.role !== 'owner') {
      query = query.or(`scope.eq.global,and(scope.eq.personal,owner_user_id.eq.${req.user.id})`);
    }

    const { data, error } = await query;
    if (error) throw error;

    res.json({ ok: true, senders: data || [] });
  } catch (err) {
    next(err);
  }
});

senderRouter.post('/pair', async (req, res, next) => {
  try {
    const rawPhone = req.body?.phone_number;
    const cleanPhone = normalizePhone(rawPhone);
    const label = String(req.body?.label || '').trim().slice(0, 80) || `Sender ${cleanPhone.slice(-4)}`;
    const scope = String(req.body?.scope || 'personal').trim();

    if (!cleanPhone || cleanPhone.length < 9 || cleanPhone.length > 20) {
      throw new AppError(400, 'ERR_VALIDATION', 'Nomor WhatsApp sender tidak valid (gunakan format 628xxx).');
    }

    if (!['personal', 'global', 'owner_only'].includes(scope)) {
      throw new AppError(400, 'ERR_VALIDATION', 'Scope sender harus personal, global, atau owner_only.');
    }

    if (scope !== 'personal' && req.user.role !== 'owner') {
      throw new AppError(403, 'ERR_FORBIDDEN_OWNER_ONLY', 'Hanya Owner yang dapat menambahkan Sender Global atau Owner Only.');
    }

    const sessionId = `${scope}_${req.user.username}_${crypto.randomBytes(4).toString('hex')}`;

    const { data: sender, error } = await supabase
      .from('wa_senders')
      .insert({
        owner_user_id: req.user.id,
        scope,
        session_id: sessionId,
        label,
        phone_number: cleanPhone,
        status: 'pairing',
      })
      .select('*')
      .single();

    if (error) throw error;

    const pairing = await startSenderSession({
      sessionId,
      phoneNumber: cleanPhone,
      requestPairing: true,
    });

    res.json({
      ok: true,
      sender,
      pairing_code: pairing?.pairing_code || null,
      qr: pairing?.qr || null,
    });
  } catch (err) {
    next(err);
  }
});

senderRouter.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const { data: sender, error: findErr } = await supabase
      .from('wa_senders')
      .select('*')
      .eq('id', id)
      .maybeSingle();

    if (findErr) throw findErr;
    if (!sender) {
      throw new AppError(404, 'ERR_NOT_FOUND', 'Sender tidak ditemukan.');
    }

    if (req.user.role !== 'owner' && (sender.scope !== 'personal' || sender.owner_user_id !== req.user.id)) {
      throw new AppError(403, 'ERR_FORBIDDEN_OWNER_ONLY', 'Anda tidak memiliki akses untuk menghapus sender ini.');
    }

    await stopAndDeleteSenderSession(sender.session_id);

    const { error: delErr } = await supabase.from('wa_senders').delete().eq('id', id);
    if (delErr) throw delErr;

    res.json({ ok: true, deleted_id: id });
  } catch (err) {
    next(err);
  }
});
