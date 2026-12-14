import { supabase } from '../../config/supabase.js';
import { buildAnnouncementDraft, sendErrorAlertToOwner } from '../telegram/errorNotifier.js';

const THROTTLE_MS = 3 * 60 * 1000;
// ponytail: in-memory throttle map, move to Redis only if running multi-instance backend
const lastSentMap = new Map();

export async function reportSystemError({
  source = 'backend_api',
  errorCode = 'UNHANDLED_ERROR',
  technicalMessage = 'Unknown error',
  reportedByUserId = null,
}) {
  const validSource = ['backend_api', 'baileys', 'telegram_bot', 'flutter_app'].includes(source)
    ? source
    : 'backend_api';
  const cleanCode = String(errorCode || 'UNHANDLED_ERROR').slice(0, 60);
  const cleanMessage = String(technicalMessage || 'Unknown error').slice(0, 2000);
  const announcementDraft = buildAnnouncementDraft(validSource);

  const throttleKey = `${validSource}:${cleanCode}`;
  const now = Date.now();
  const lastSent = lastSentMap.get(throttleKey) || 0;
  let sentToTelegram = false;

  if (now - lastSent >= THROTTLE_MS) {
    sentToTelegram = await sendErrorAlertToOwner({
      source: validSource,
      errorCode: cleanCode,
      technicalMessage: cleanMessage,
      announcementDraft,
    });
    if (sentToTelegram) {
      lastSentMap.set(throttleKey, now);
    }
  }

  try {
    const { data } = await supabase
      .from('error_logs')
      .insert({
        source: validSource,
        error_code: cleanCode,
        technical_message: cleanMessage,
        user_announcement_draft: announcementDraft,
        reported_by_user_id: reportedByUserId,
        sent_to_telegram: sentToTelegram,
      })
      .select('id, created_at')
      .single();

    return {
      logged: true,
      id: data?.id || null,
      sent_to_telegram: sentToTelegram,
      announcement_draft: announcementDraft,
    };
  } catch (dbErr) {
    console.error('[errorReporter] Failed saving error_logs:', dbErr.message);
    return {
      logged: false,
      sent_to_telegram: sentToTelegram,
      announcement_draft: announcementDraft,
    };
  }
}
