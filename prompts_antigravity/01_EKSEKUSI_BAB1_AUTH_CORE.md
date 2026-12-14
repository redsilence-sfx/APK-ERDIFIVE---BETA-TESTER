# PROMPT ANTIGRAVITY 01 — Eksekusi BAB 1 (Auth, Device Lock, Auto-Expiry, Blacklist & Bot `/create_key`)

Copy-paste ke Agent Antigravity setelah Prompt 00 selesai dan SQL Supabase sudah dijalankan:

```text
Sekarang kita eksekusi **BAB 1 proyek `erdifive`** secara modular.

### Dokumen Acuan Wajib Dibaca Dulu
- `.antigravity/rules.md`
- `docs/bab1/01_prd_dan_bisnis.md`
- `docs/bab1/02_auth_dan_device_lock.md`
- `docs/bab1/03_expiry_forcelogout_blacklist.md`
- `docs/bab1/04_api_contract_bab1.md`
- `database/01_bab1_auth_device_blacklist.sql`

### Aturan Eksekusi
- Terapkan `/ponytail`: kode modular (pisahkan service, routes, middleware, jobs — jangan menumpuk dalam 1 file), bersih, tanpa over-engineering, ketat di keamanan.
- DILARANG membuat file `.md`/`.txt` laporan setelah selesai.
- JANGAN kerjakan Baileys/Owner Dashboard (Bab 2) atau UI final Stitch (Bab 3) pada langkah ini.

### Deliverable BAB 1
1. **`backend_bot/` (Node.js ESM `"type": "module"`):**
   - Setup `package.json`, `.env.example`, `src/config/env.js`, `src/config/supabase.js`.
   - Implementasi `src/scripts/seedOwner.js` (membuat akun `owner` pertama kali secara idempotent).
   - Implementasi `src/middleware/requireActiveAuth.js` & `src/middleware/requireOwner.js` sesuai urutan validasi `02_auth_dan_device_lock.md`.
   - Implementasi `src/modules/auth/auth.service.js` & `auth.routes.js` (`GET /api/health`, `POST /api/auth/login` dengan Strict Device Lock & Auto-Blacklist saat memaksa login setelah expired, `GET /api/auth/me`, `POST /api/auth/logout`).
   - Implementasi `src/jobs/expiryWatcher.js` (cek expired tiap 60 detik & naikkan `token_version`).
   - Implementasi `src/modules/telegram/adminBot.js` (terkunci ke `OWNER_TELEGRAM_ID`) dengan `/menu` dan `/create_key @username,1minggu` / `1bulan`.
   - Buat `src/index.js` yang menyalakan Express, Bot Telegram, dan ExpiryWatcher.

2. **`mobile_app/` (Flutter Feature-First):**
   - Inisialisasi proyek Flutter + folder `assets/images/` di `pubspec.yaml`.
   - Buat modul core auth: `DeviceIdService` (`flutter_secure_storage` + UUID v4), `DioClient` + `AuthInterceptor` (otomatis `forceLogout()` pada error expired/blacklist/device mismatch), `AuthRealtimeService` (Supabase Realtime listener pada tabel `users`), dan `AuthProvider` (`flutter_riverpod`).
   - Buat halaman login & placeholder minimal sementara hanya untuk memastikan build & alur login/logout berjalan mulus.

3. **Verifikasi:**
   - Jalankan `npm install` & cek sintaks backend.
   - Jalankan `flutter pub get` & `flutter analyze` tanpa error.
   - Tampilkan panduan singkat di chat untuk mengisi `.env`, menjalankan `seedOwner.js`, dan mengetes `/create_key` + login.
```
