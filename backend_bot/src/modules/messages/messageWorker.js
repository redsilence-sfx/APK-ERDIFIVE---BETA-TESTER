import { supabase } from '../../config/supabase.js';
import { sendPlainGreeting } from '../baileys/baileysManager.js';
import { reportSystemError } from '../errors/errorReporter.service.js';

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

export async function dispatchGreetingJob(job, sender) {
  const delayMs =
    job.delay_unit === 'minutes'
      ? job.delay_value * 60 * 1000
      : job.delay_value * 1000;

  await supabase
    .from('message_jobs')
    .update({ status: 'sending' })
    .eq('id', job.id);

  let sentCount = 0;
  let lastError = null;

  for (let i = 0; i < job.repeat_count; i += 1) {
    if (i > 0) {
      await sleep(delayMs);
    }
    try {
      await sendPlainGreeting(sender.session_id, job.target_number, job.greeting_text);
      sentCount += 1;
      await supabase
        .from('message_jobs')
        .update({ sent_count: sentCount })
        .eq('id', job.id);
    } catch (err) {
      lastError = err.message || 'Gagal kirim pesan WhatsApp';
      await reportSystemError({
        source: 'baileys',
        errorCode: 'WA_SEND_MESSAGE_FAILED',
        technicalMessage: `Job ${job.id} sender ${sender.session_id} -> ${lastError}`,
        reportedByUserId: job.user_id,
      });
      break;
    }
  }

  let finalStatus = 'failed';
  if (sentCount === job.repeat_count) {
    finalStatus = 'completed';
  } else if (sentCount > 0) {
    finalStatus = 'partial';
  }

  await supabase
    .from('message_jobs')
    .update({
      sent_count: sentCount,
      status: finalStatus,
      error_detail: lastError,
      completed_at: new Date().toISOString(),
    })
    .eq('id', job.id);
}
