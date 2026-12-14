import crypto from 'node:crypto';
import bcrypt from 'bcryptjs';
import { Telegraf } from 'telegraf';
import { env } from '../../config/env.js';
import { supabase } from '../../config/supabase.js';
import { calcPackageExpiry, formatWib, normalizeUsername } from '../../utils/errors.js';
import { reportSystemError } from '../errors/errorReporter.service.js';
import { bindTelegramBot } from './errorNotifier.js';

function randomPassword(length = 10) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
  const bytes = crypto.randomBytes(length);
  let out = '';
  for (let i = 0; i < length; i += 1) {
    out += chars[bytes[i] % chars.length];
  }
  return out;
}

export function createAdminBot() {
  const bot = new Telegraf(env.telegramBotToken);
  bindTelegramBot(bot);

  bot.use(async (ctx, next) => {
    if (ctx.from?.id !== env.ownerTelegramId) return;
    await next();
  });

  bot.catch(async (err) => {
    console.error('[adminBot] Telegraf error:', err.message);
    await reportSystemError({
      source: 'telegram_bot',
      errorCode: 'TELEGRAF_BOT_ERROR',
      technicalMessage: err.message || String(err),
    });
  });

  const handleMenu = async (ctx) => {
    const [usersRes, sendersRes] = await Promise.all([
      supabase.from('users').select('account_status').eq('role', 'buyer'),
      supabase.from('wa_senders').select('status, scope'),
    ]);

    const buyers = usersRes.data || [];
    const senders = sendersRes.data || [];
    const activeBuyers = buyers.filter((u) => u.account_status === 'active').length;
    const blacklistedBuyers = buyers.filter((u) => u.account_status === 'blacklisted').length;
    const onlineSenders = senders.filter((s) => s.status === 'connected').length;

    const msg = [
      '🛡️ <b>erdifive Admin Bot</b>',
      '',
      `• Sender Online: <b>${onlineSenders} / ${senders.length}</b>`,
      `• Pembeli Aktif: <b>${activeBuyers}</b>`,
      `• Pembeli Blacklist: <b>${blacklistedBuyers}</b>`,
      '',
      '<b>Perintah Tersedia:</b>',
      '1. <code>/menu</code> — Status server & panduan',
      '2. <code>/create_key @username,1minggu</code> — Paket 7 hari (Rp15.000)',
      '3. <code>/create_key @username,1bulan</code> — Paket 30 hari (Rp30.000)',
    ].join('\n');

    await ctx.reply(msg, { parse_mode: 'HTML' });
  };

  bot.start(handleMenu);
  bot.command('menu', handleMenu);

  bot.command('create_key', async (ctx) => {
    const text = ctx.message?.text || '';
    const arg = text.replace(/^\/create_key(@\w+)?\s*/i, '').trim();
    const parts = arg.split(',').map((p) => p.trim());

    if (parts.length !== 2) {
      await ctx.reply(
        'Format salah.\nGunakan:\n/create_key @username,1minggu\natau\n/create_key @username,1bulan'
      );
      return;
    }

    const username = normalizeUsername(parts[0]);
    const packageType = parts[1].toLowerCase();

    if (!username || username.length < 3 || username.length > 50 || !/^[a-z0-9._-]+$/.test(username)) {
      await ctx.reply('Username tidak valid. Gunakan huruf kecil/angka/titik/underscore (3–50 karakter).');
      return;
    }

    if (!['1minggu', '1bulan'].includes(packageType)) {
      await ctx.reply('Paket tidak valid. Pilih 1minggu atau 1bulan.');
      return;
    }

    const { data: existing } = await supabase
      .from('users')
      .select('id, role')
      .eq('username', username)
      .maybeSingle();

    if (existing) {
      await ctx.reply(`Username @${username} sudah terdaftar.`);
      return;
    }

    const rawPassword = randomPassword(10);
    const passwordHash = await bcrypt.hash(rawPassword, 10);
    const expiredAt = calcPackageExpiry(packageType);

    const { error } = await supabase.from('users').insert({
      username,
      password_hash: passwordHash,
      role: 'buyer',
      package_type: packageType,
      account_status: 'active',
      expired_at: expiredAt.toISOString(),
      created_by_tg_id: ctx.from.id,
    });

    if (error) {
      await ctx.reply(`Gagal membuat akun: ${error.message}`);
      return;
    }

    const reply = [
      '✅ <b>Akun erdifive Berhasil Dibuat</b>',
      '',
      'Salin & kirim ke pembeli:',
      '<pre>' +
        `Akun erdifive Anda sudah aktif!\n` +
        `Username : ${username}\n` +
        `Password : ${rawPassword}\n` +
        `Paket    : ${packageType === '1bulan' ? '1 Bulan (30 Hari)' : '1 Minggu (7 Hari)'}\n` +
        `Expired  : ${formatWib(expiredAt)}\n` +
        `Catatan  : Akun terkunci otomatis pada 1 perangkat.` +
      '</pre>',
    ].join('\n');

    await ctx.reply(reply, { parse_mode: 'HTML' });
  });

  return bot;
}
