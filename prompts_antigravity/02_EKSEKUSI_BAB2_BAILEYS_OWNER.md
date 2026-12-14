# PROMPT ANTIGRAVITY 02 — Eksekusi BAB 2 (Baileys Stabil, Kirim Pesan, Dashboard Owner, Error Reporter & Pop-up)

Copy-paste ke Agent Antigravity setelah BAB 1 terverifikasi jalan:

```text
Lanjutkan pengembangan `erdifive` ke **BAB 2** secara modular di atas fondasi Bab 1.

### Dokumen Acuan Wajib Dibaca Dulu
- `.antigravity/rules.md`
- `docs/bab2/01_arsitektur_modular_backend.md`
- `docs/bab2/02_baileys_rennshit_stability.md`
- `docs/bab2/03_dashboard_owner_dan_popup.md`
- `docs/bab2/04_telegram_bot_dan_error_reporter.md`
- `docs/bab2/05_api_contract_bab2.md`
- `database/02_bab2_baileys_owner_monitoring.sql`

### Aturan Eksekusi
- Terapkan `/ponytail` & arsitektur modular per domain (`modules/baileys`, `modules/messages`, `modules/owner`, `modules/errors`).
- DILARANG membuat file `.md`/`.txt` ringkasan setelah selesai.

### Deliverable BAB 2
1. **Engine WhatsApp Anti-Disconnect (`backend_bot/src/modules/baileys/`):**
   - Pasang `"@whiskeysockets/baileys": "github:rennshit/baileys#main"` di `package.json`.
   - Bangun `sessionRegistry.js` (single-instance socket lock) dan `baileysManager.js`:
     - Fingerprint `Browsers.renn("Chrome")` (dengan fallback aman), `syncFullHistory: false`, persistensi `sessions/<session_id>/`.
     - Single-shot `requestPairingCode` saat `qr` siap + dukungan QR data.
     - Smart Reconnect exponential backoff (`3s -> 6s -> 15s -> 30s`) untuk disconnect sementara (`515`/network), dan stop + alert Telegram untuk `401 loggedOut`.
     - Auto-restore sender aktif saat startup server + hook pemutusan sender pribadi saat user buyer expired (hubungkan ke `expiryWatcher.js`).
   - Bangun `sender.routes.js` (`GET /api/senders`, `POST /api/senders/pair`, `DELETE /api/senders/:id`) dengan pemisahan ketat scope `personal`, `global`, dan `owner_only`.

2. **Pengiriman Pesan Salam (`backend_bot/src/modules/messages/`):**
   - Bangun `greetingPresets.js`, `messageWorker.js` (validasi keras `repeat_count` `1..4`, durasi `Detik/Menit`, kirim teks biasa pakai `{ noSelfSync: true }`, simpan progres ke `message_jobs`), dan `message.routes.js` (`GET /api/dashboard/home`, `GET /api/messages/presets`, `POST /api/messages/send`, `GET /api/messages/history`).

3. **Dashboard Owner & Pop-up Information (`backend_bot/src/modules/owner/`):**
   - Implementasikan seluruh endpoint Owner (`overview`, `stats`, `users`, `blacklist`, `unblacklist`, `activities`, `announcements` CRUD) dengan guard `requireOwner`, plus `GET /api/announcements/active` untuk semua user login.

4. **Auto-Error Detector -> Bot Telegram (`backend_bot/src/modules/errors/` & `telegram/errorNotifier.js`):**
   - Pasang `globalErrorHandler.js` di Express, tangkap error Baileys/Bot, dan sediakan `POST /api/errors/report` untuk error dari Flutter.
   - Simpan ke `error_logs`, beri anti-spam throttle 3 menit, dan kirim pesan ke `OWNER_TELEGRAM_ID` berisi detail teknis + **blok teks pengumuman siap copy-paste** ke fitur Pop-up Information.

5. **Data Layer Flutter (`mobile_app/`):**
   - Tambahkan repository & Riverpod provider modular untuk `home`, `sender`, `composer`, `owner_dashboard`, `owner_stats`, `announcements` (Realtime listener), dan `ErrorReporterService` (hook `FlutterError.onError` & `PlatformDispatcher.instance.onError`).

6. **Verifikasi:**
   - Cek startup server backend (pastikan tidak ada syntax/import error pada Baileys ESM), serta jalankan `flutter analyze` tanpa error.
```
