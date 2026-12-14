import { supabase } from '../config/supabase.js';
import { disconnectUserPersonalSenders } from '../modules/baileys/baileysManager.js';
import { reportSystemError } from '../modules/errors/errorReporter.service.js';

export async function runExpiryCheck() {
  const nowIso = new Date().toISOString();
  const { data: expiredUsers, error } = await supabase
    .from('users')
    .select('id, username, token_version')
    .eq('role', 'buyer')
    .eq('account_status', 'active')
    .lte('expired_at', nowIso);

  if (error) {
    throw error;
  }

  for (const user of expiredUsers || []) {
    await supabase
      .from('users')
      .update({
        account_status: 'expired',
        token_version: user.token_version + 1,
      })
      .eq('id', user.id);

    await disconnectUserPersonalSenders(user.id, 'BUYER_PACKAGE_EXPIRED');
    console.log(`[expiryWatcher] Expired buyer @${user.username}`);
  }
}

export function startExpiryWatcher(intervalMs = 60_000) {
  runExpiryCheck().catch((err) => {
    console.error('[expiryWatcher] Initial check failed:', err.message);
  });

  const timer = setInterval(() => {
    runExpiryCheck().catch((err) => {
      console.error('[expiryWatcher] Sweep failed:', err.message);
      reportSystemError({
        source: 'backend_api',
        errorCode: 'EXPIRY_WATCHER_ERROR',
        technicalMessage: err.message || String(err),
      }).catch(() => {});
    });
  }, intervalMs);

  return () => clearInterval(timer);
}
