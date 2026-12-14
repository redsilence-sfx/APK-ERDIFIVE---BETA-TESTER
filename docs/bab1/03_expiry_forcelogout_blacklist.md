# BAB 1.3 — Auto-Expiry, Force Logout & Blacklist Permanen

## 1. Siklus Status Akun
`active` --(NOW >= expired_at)--> `expired` --(Memaksa Login Lagi)--> `blacklisted` --(Owner Unblacklist + Perpanjang Paket)--> `active`

## 2. Expiry Watcher (Backend Job — Tiap 60 Detik)
- Cari semua `buyer` dengan `account_status = 'active'` dan `expired_at <= NOW()`.
- Update `account_status = 'expired'` dan `token_version = token_version + 1`.
- Putus koneksi sender pribadi (`scope = 'personal'`) milik user tersebut agar tidak lagi aktif di background.

## 3. Force Logout 2 Lapis di Flutter
- **Lapis 1 (Supabase Realtime):** Subscribe ke tabel `users` filter `id=eq.<user_id>`. Begitu `account_status` berubah ke `expired`/`blacklisted` atau `token_version` bertambah -> langsung panggil `forceLogout(reason)` (hapus token lokal, tutup realtime, reset navigasi ke `/login`, tampilkan dialog alasan).
- **Lapis 2 (Dio HTTP Interceptor):** Setiap response error `ERR_ACCOUNT_EXPIRED`, `ERR_SESSION_REVOKED`, `ERR_ACCOUNT_BLACKLISTED`, `ERR_DEVICE_BLACKLISTED`, atau `ERR_DEVICE_MISMATCH` langsung memicu `forceLogout(reason)`.

## 4. Auto-Blacklist Permanen
Jika user `expired` memaksa login:
- Update `users`: `account_status = 'blacklisted'`, `token_version = token_version + 1`, `blacklisted_at = NOW()`, `blacklist_reason = 'FORCED_LOGIN_AFTER_EXPIRY'`.
- Insert/Upsert ke `blacklisted_devices` dengan `is_active = TRUE`.
- Tidak ada fitur buka blokir mandiri; hanya Owner yang bisa membuka lewat Dashboard Owner (atau menu Owner) setelah pembeli menghubungi Owner.
