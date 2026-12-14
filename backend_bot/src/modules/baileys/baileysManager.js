import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pino from 'pino';
import * as baileys from '@whiskeysockets/baileys';
import { supabase } from '../../config/supabase.js';
import { normalizePhone } from '../../utils/errors.js';
import { reportSystemError } from '../errors/errorReporter.service.js';
import {
  clearReconnectTimer,
  disposeSession,
  getSession,
  setSession,
} from './sessionRegistry.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SESSIONS_ROOT = path.resolve(__dirname, '../../../sessions');
const BACKOFF_MS = [3000, 6000, 15000, 30000, 30000, 30000];
const silentLogger = pino({ level: 'silent' });

const makeWASocket = baileys.default?.default || baileys.default || baileys.makeWASocket;
const { useMultiFileAuthState, DisconnectReason, Browsers, fetchLatestBaileysVersion } = baileys;

function getBrowserTuple() {
  if (typeof Browsers?.renn === 'function') {
    return Browsers.renn('Chrome');
  }
  return ['Ubuntu', 'Chrome', '20.0.04'];
}

function formatPairingCode(code) {
  const clean = String(code || '').replace(/[^A-Za-z0-9]/g, '').toUpperCase();
  if (clean.length === 8) return `${clean.slice(0, 4)}-${clean.slice(4)}`;
  return clean;
}

async function updateSenderDb(sessionId, patch) {
  const { error } = await supabase
    .from('wa_senders')
    .update(patch)
    .eq('session_id', sessionId);
  if (error) {
    console.error(`[baileys] Failed updating wa_senders (${sessionId}):`, error.message);
  }
}

export async function removeSessionDir(sessionId) {
  const dir = path.join(SESSIONS_ROOT, sessionId);
  await fs.rm(dir, { recursive: true, force: true }).catch(() => {});
}

export async function startSenderSession({
  sessionId,
  phoneNumber,
  requestPairing = false,
  attempt = 0,
}) {
  const cleanPhone = normalizePhone(phoneNumber);
  const sessionDir = path.join(SESSIONS_ROOT, sessionId);
  await fs.mkdir(sessionDir, { recursive: true });

  disposeSession(sessionId);

  const { state, saveCreds } = await useMultiFileAuthState(sessionDir);
  let version;
  try {
    const latest = await fetchLatestBaileysVersion();
    version = latest?.version;
  } catch {
    version = undefined;
  }

  let credsChain = Promise.resolve();
  const safeSaveCreds = () => {
    credsChain = credsChain.then(() => saveCreds()).catch((err) => {
      console.error(`[baileys] saveCreds error (${sessionId}):`, err.message);
    });
  };

  const sock = makeWASocket({
    ...(version ? { version } : {}),
    auth: state,
    logger: silentLogger,
    browser: getBrowserTuple(),
    printQRInTerminal: false,
    syncFullHistory: false,
    markOnlineOnConnect: false,
    connectTimeoutMs: 60000,
    defaultQueryTimeoutMs: 60000,
    keepAliveIntervalMs: 25000,
  });

  const entry = setSession(sessionId, {
    sock,
    phoneNumber: cleanPhone,
    status: requestPairing ? 'pairing' : 'reconnecting',
    attempts: attempt,
    reconnectTimer: null,
    manualStop: false,
    lastQr: null,
    lastPairingCode: null,
  });

  sock.ev.on('creds.update', safeSaveCreds);

  let pairingResolve = null;
  const pairingPromise = requestPairing
    ? new Promise((resolve) => {
        pairingResolve = resolve;
        setTimeout(() => {
          resolve({
            pairing_code: entry.lastPairingCode,
            qr: entry.lastQr,
          });
        }, 20000);
      })
    : null;

  let pairingRequested = false;

  sock.ev.on('connection.update', async (update) => {
    const current = getSession(sessionId);
    if (!current || current.sock !== sock || current.manualStop) return;

    const { connection, lastDisconnect, qr } = update;

    if (qr) {
      current.lastQr = qr;
      if (requestPairing && !pairingRequested && !state.creds.registered) {
        pairingRequested = true;
        setTimeout(async () => {
          try {
            if (current.manualStop || current.sock !== sock) return;
            const rawCode = await sock.requestPairingCode(cleanPhone);
            const formatted = formatPairingCode(rawCode);
            current.lastPairingCode = formatted;
            await updateSenderDb(sessionId, {
              status: 'pairing',
              last_pairing_code: formatted,
            });
            pairingResolve?.({ pairing_code: formatted, qr: current.lastQr });
          } catch (err) {
            console.error(`[baileys] requestPairingCode failed (${sessionId}):`, err.message);
            pairingResolve?.({ pairing_code: null, qr: current.lastQr, error: err.message });
          }
        }, 1500);
      }
    }

    if (connection === 'open') {
      clearReconnectTimer(sessionId);
      current.attempts = 0;
      current.status = 'connected';
      current.lastQr = null;
      await updateSenderDb(sessionId, {
        status: 'connected',
        last_connected_at: new Date().toISOString(),
        last_disconnect_reason: null,
      });
      pairingResolve?.({ pairing_code: current.lastPairingCode, qr: null, connected: true });
      return;
    }

    if (connection === 'close') {
      const statusCode =
        lastDisconnect?.error?.output?.statusCode ??
        lastDisconnect?.error?.statusCode ??
        0;
      const reasonText =
        lastDisconnect?.error?.message || `Disconnect code ${statusCode}`;

      const isLoggedOut =
        statusCode === DisconnectReason.loggedOut || statusCode === 401;

      if (isLoggedOut) {
        disposeSession(sessionId);
        await removeSessionDir(sessionId);
        await updateSenderDb(sessionId, {
          status: 'disconnected',
          last_disconnect_reason: `loggedOut (401): ${reasonText}`,
        });
        await reportSystemError({
          source: 'baileys',
          errorCode: 'WA_LOGGED_OUT_401',
          technicalMessage: `Sender ${sessionId} (${cleanPhone}) loggedOut: ${reasonText}`,
        });
        return;
      }

      if (current.attempts >= BACKOFF_MS.length) {
        disposeSession(sessionId);
        await updateSenderDb(sessionId, {
          status: 'disconnected',
          last_disconnect_reason: `Max reconnect reached: ${reasonText}`,
        });
        await reportSystemError({
          source: 'baileys',
          errorCode: 'WA_RECONNECT_EXHAUSTED',
          technicalMessage: `Sender ${sessionId} (${cleanPhone}) gagal reconnect setelah ${BACKOFF_MS.length} percobaan: ${reasonText}`,
        });
        return;
      }

      const waitMs = BACKOFF_MS[current.attempts];
      const nextAttempt = current.attempts + 1;
      current.status = 'reconnecting';
      await updateSenderDb(sessionId, {
        status: 'reconnecting',
        last_disconnect_reason: `${reasonText} (retry ${nextAttempt}/${BACKOFF_MS.length})`,
      });

      current.reconnectTimer = setTimeout(() => {
        const latestEntry = getSession(sessionId);
        if (!latestEntry || latestEntry.manualStop) return;
        startSenderSession({
          sessionId,
          phoneNumber: cleanPhone,
          requestPairing: false,
          attempt: nextAttempt,
        }).catch((err) => {
          console.error(`[baileys] Reconnect failed (${sessionId}):`, err.message);
        });
      }, waitMs);
    }
  });

  if (pairingPromise) {
    return pairingPromise;
  }

  return { pairing_code: null, qr: null };
}

export async function stopAndDeleteSenderSession(sessionId) {
  disposeSession(sessionId);
  await removeSessionDir(sessionId);
}

export async function disconnectUserPersonalSenders(userId, reason = 'ACCOUNT_EXPIRED_OR_BLACKLISTED') {
  const { data: senders } = await supabase
    .from('wa_senders')
    .select('id, session_id')
    .eq('owner_user_id', userId)
    .eq('scope', 'personal');

  for (const s of senders || []) {
    disposeSession(s.session_id);
    await updateSenderDb(s.session_id, {
      status: 'disconnected',
      last_disconnect_reason: reason,
    });
  }
}

export async function restoreConnectedSenders() {
  const { data: senders, error } = await supabase
    .from('wa_senders')
    .select('session_id, phone_number, scope, owner_user_id, users:owner_user_id(role, account_status, expired_at)')
    .in('status', ['connected', 'reconnecting']);

  if (error) {
    console.error('[baileys] restoreConnectedSenders query failed:', error.message);
    return;
  }

  for (const s of senders || []) {
    if (s.scope === 'personal' && s.users) {
      const expired =
        s.users.role === 'buyer' &&
        (s.users.account_status !== 'active' ||
          (s.users.expired_at && Date.now() >= new Date(s.users.expired_at).getTime()));
      if (expired) {
        await updateSenderDb(s.session_id, {
          status: 'disconnected',
          last_disconnect_reason: 'Owner account inactive on restore',
        });
        continue;
      }
    }

    const dir = path.join(SESSIONS_ROOT, s.session_id);
    try {
      await fs.access(path.join(dir, 'creds.json'));
      await startSenderSession({
        sessionId: s.session_id,
        phoneNumber: s.phone_number,
        requestPairing: false,
      });
    } catch {
      await updateSenderDb(s.session_id, {
        status: 'disconnected',
        last_disconnect_reason: 'Session credentials missing on disk',
      });
    }
  }
}

export async function sendPlainGreeting(sessionId, targetPhone, text) {
  const entry = getSession(sessionId);
  if (!entry?.sock || entry.status !== 'connected') {
    throw new Error('Sender belum terhubung (status bukan connected).');
  }
  const jid = `${normalizePhone(targetPhone)}@s.whatsapp.net`;
  await entry.sock.sendMessage(jid, { text }, { noSelfSync: true });
}
