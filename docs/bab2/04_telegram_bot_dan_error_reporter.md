# BAB 2.4 — Bot Telegram Simpel & Auto-Error Detector

## 1. Bot Telegram (`src/modules/telegram/adminBot.js`)
- Library: `telegraf`, menggunakan `TELEGRAM_BOT_TOKEN` dari `.env` (token dari `@BotFather`).
- Keamanan: Middleware bot memverifikasi `ctx.from?.id === Number(process.env.OWNER_TELEGRAM_ID)`. Pesan dari akun lain diabaikan total.
- **Command Utama (Simpel & Fokus):**
  1. `/menu` — Menampilkan status singkat server (jumlah sender online, total user aktif/blacklist) dan panduan format command.
  2. `/create_key @username,1minggu` atau `/create_key @username,1bulan` — Membuat akun pembeli baru di Supabase dan membalas Username, Password, serta Tanggal Kadaluarsa (WIB).

## 2. Sistem Pendeteksi Error Otomatis -> Bot Telegram
Seluruh error dari sistem wajib terpusat lewat `errorReporter.service.js`:
- **Sumber Error yang Ditangkap:**
  1. `backend_api`: uncaught Express errors, error koneksi Supabase, gagal endpoint.
  2. `baileys`: gagal kirim pesan, sender `loggedOut (401)`, gagal reconnect setelah batas percobaan.
  3. `telegram_bot`: error handler internal bot.
  4. `flutter_app`: error global Flutter (`FlutterError.onError` & `PlatformDispatcher.instance.onError`) yang dikirim ke `POST /api/errors/report`.
- **Anti-Spam Throttle:** Error identik dengan `source + error_code` yang sama dibatasi maksimal 1 notifikasi Telegram per 3 menit (tetap dicatat di tabel `error_logs`).
- **Format Pesan Telegram Otomatis (Siap Copy-Paste ke Pop-up Information):**
  Bot mengirim 2 bagian jelas dalam satu pesan ke `OWNER_TELEGRAM_ID`:
  1. **Ringkasan Teknis:** Sumber, kode error, waktu WIB, dan pesan teknis singkat.
  2. **Teks Pengumuman Siap Salin (`monospace` / tinggal ketuk untuk copy di Telegram):**
     Contoh otomatis disesuaikan jenis errornya:
     - Jika `baileys` / sender gangguan:
       `Halo pengguna erdifive, saat ini sedang terjadi kendala sementara pada server koneksi WhatsApp. Tim kami sedang melakukan pemulihan agar pengiriman kembali normal. Mohon tunggu beberapa saat.`
     - Jika `backend_api` / database gangguan:
       `Halo pengguna erdifive, sistem sedang mengalami kendala teknis sementara. Kami sedang melakukan perbaikan segera, terima kasih atas kesabarannya.`
     Owner tinggal sekali salin teks tersebut lalu menempelkannya ke fitur **Pop-up Information** di Dashboard Owner.
