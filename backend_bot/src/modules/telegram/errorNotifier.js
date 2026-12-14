import { env } from '../../config/env.js';
import { formatWib } from '../../utils/errors.js';

let botInstance = null;

export function bindTelegramBot(bot) {
  botInstance = bot;
}

export function buildAnnouncementDraft(source) {
  if (source === 'baileys') {
    return 'Halo pengguna erdifive, saat ini sedang terjadi kendala sementara pada server koneksi WhatsApp. Tim kami sedang melakukan pemulihan agar pengiriman kembali normal. Mohon tunggu beberapa saat.';
  }
  if (source === 'flutter_app') {
    return 'Halo pengguna erdifive, kami mendeteksi gangguan ringan pada aplikasi. Silakan muat ulang aplikasi dalam beberapa saat sementara tim kami melakukan perbaikan.';
  }
  return 'Halo pengguna erdifive, sistem sedang mengalami kendala teknis sementara. Kami sedang melakukan perbaikan segera, terima kasih atas kesabarannya.';
}

function escapeHtml(text) {
  return String(text || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

export async function sendErrorAlertToOwner({ source, errorCode, technicalMessage, announcementDraft }) {
  if (!botInstance || !env.ownerTelegramId) return false;

  const text = [
    '⚠️ <b>AUTO-ERROR DETECTOR — ERDIFIVE</b>',
    '',
    `• <b>Sumber:</b> <code>${escapeHtml(source)}</code>`,
    `• <b>Kode:</b> <code>${escapeHtml(errorCode || 'UNHANDLED')}</code>`,
    `• <b>Waktu:</b> ${escapeHtml(formatWib(new Date()))}`,
    `• <b>Detail Teknis:</b> ${escapeHtml(String(technicalMessage || '').slice(0, 600))}`,
    '',
    '📋 <b>Teks Pengumuman Siap Salin (Pop-up Information):</b>',
    `<pre>${escapeHtml(announcementDraft)}</pre>`,
  ].join('\n');

  try {
    await botInstance.telegram.sendMessage(env.ownerTelegramId, text, {
      parse_mode: 'HTML',
    });
    return true;
  } catch (err) {
    console.error('[errorNotifier] Failed to notify Telegram:', err.message);
    return false;
  }
}
