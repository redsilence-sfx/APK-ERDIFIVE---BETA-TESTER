# BAB 2.1 — Arsitektur Modular Backend (`backend_bot/`)

Seluruh backend berjalan dalam **1 proyek Node.js ESM (`"type": "module"`)** yang ringan untuk lokal dan langsung siap di-upload ke panel **Pterodactyl** tanpa ubah struktur.

## Struktur Folder Modular
```text
backend_bot/
├── package.json                      # Dependency termasuk "@whiskeysockets/baileys": "github:rennshit/baileys#main"
├── .env.example                      # Template variabel rahasia (tanpa hardcode)
├── sessions/                         # Folder sesi auth Baileys persisten (masuk .gitignore)
└── src/
    ├── index.js                      # Entry point: jalankan Express, Bot Telegram, ExpiryWatcher, Auto-Restore Senders
    ├── config/
    │   ├── env.js                    # Validasi variabel .env saat startup
    │   └── supabase.js               # Client Supabase service_role
    ├── middleware/
    │   ├── requireActiveAuth.js      # Validasi JWT + token_version + expiry + device lock
    │   ├── requireOwner.js           # Guard khusus role owner
    │   └── globalErrorHandler.js     # Tangkap error -> simpan error_logs -> kirim ke Telegram
    ├── modules/
    │   ├── auth/
    │   │   ├── auth.service.js
    │   │   └── auth.routes.js
    │   ├── baileys/
    │   │   ├── sessionRegistry.js    # Map single-instance socket lock + reconnect tracker
    │   │   ├── baileysManager.js     # Koneksi stabil rennshit/baileys + pairing code/QR
    │   │   └── sender.routes.js      # Add/List/Delete sender (personal/global/owner_only)
    │   ├── messages/
    │   │   ├── greetingPresets.js    # Template pesan salam singkat default
    │   │   ├── messageWorker.js      # Scheduler kirim 1-4 pesan dengan jeda detik/menit
    │   │   └── message.routes.js     # Endpoint kirim pesan & riwayat buyer
    │   ├── owner/
    │   │   ├── owner.service.js      # Blacklist/Unblacklist, Monitor aktivitas, Statistik, Pop-up Info
    │   │   └── owner.routes.js
    │   ├── telegram/
    │   │   ├── adminBot.js           # Bot Telegraf (/menu, /create_key) terkunci ke OWNER_TELEGRAM_ID
    │   │   └── errorNotifier.js      # Formatter pesan error + teks pengumuman siap salin ke Telegram
    │   └── errors/
    │       ├── errorReporter.service.js
    │       └── error.routes.js       # Endpoint laporan error dari Flutter app
    ├── jobs/
    │   └── expiryWatcher.js          # Cek buyer expired tiap 60 detik
    └── scripts/
        └── seedOwner.js              # Seed akun Owner pertama kali (idempotent)
```
