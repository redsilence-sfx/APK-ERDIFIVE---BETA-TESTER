# BAB 1.2 — Algoritma Autentikasi & Strict Device Lock (Anti-Share)

## 1. Identitas Perangkat di Flutter (`DeviceIdService`)
- Saat aplikasi pertama kali dibuka, Flutter mengecek key `erdifive_device_id` di `flutter_secure_storage`.
- Jika belum ada, generate UUID v4 permanen dan simpan di `flutter_secure_storage`.
- Setiap request API wajib mengirim header `X-Device-Id` (dan `X-Device-Name` opsional).

## 2. Urutan Validasi Ketat `POST /api/auth/login`
Jalankan persis sesuai urutan berikut:
1. Validasi `username`, `password`, dan `device_id` tidak kosong; normalkan `username` (trim, hapus `@`, lowercase).
2. Cek `blacklisted_devices` (`device_id = :id AND is_active = TRUE`) -> jika ada, tolak `403 ERR_DEVICE_BLACKLISTED`.
3. Cari user di `users` -> jika tidak ada, tolak `401 ERR_INVALID_CREDENTIALS`.
4. Verifikasi password via `bcrypt.compare` -> jika salah, tolak `401 ERR_INVALID_CREDENTIALS`.
5. Jika `user.account_status === 'blacklisted'` -> tolak `403 ERR_ACCOUNT_BLACKLISTED`.
6. **Khusus `buyer`:** Jika `user.account_status === 'expired'` atau `NOW() >= user.expired_at`:
   - Eksekusi **Auto-Blacklist Permanen** (lihat `03_expiry_forcelogout_blacklist.md`).
   - Tolak `403 ERR_ACCOUNT_BLACKLISTED`.
7. **Device Lock (khusus `buyer`):**
   - `bound_device_id === NULL` -> kunci akun ke perangkat ini (`UPDATE users SET bound_device_id = :device_id, first_login_at = NOW(), last_login_at = NOW()`).
   - `bound_device_id === :device_id` -> izinkan login (`UPDATE last_login_at = NOW()`).
   - `bound_device_id !== :device_id` -> **TOLAK KERAS** `403 ERR_DEVICE_MISMATCH` (*"Akun ini sudah terkunci di perangkat lain"*).
8. Terbitkan JWT dengan payload `{ sub, username, role, tv: token_version, did: device_id }`.

## 3. Middleware `requireActiveAuth`
Dipasang di seluruh endpoint terproteksi:
- Verifikasi JWT signature + cek `user.token_version === payload.tv`.
- Tolak jika `account_status === 'blacklisted'` (`403 ERR_ACCOUNT_BLACKLISTED`).
- Khusus `buyer`: jika `account_status === 'expired'` atau `NOW() >= expired_at`, update ke `expired`, naikkan `token_version`, tolak `401 ERR_ACCOUNT_EXPIRED`.
- Khusus `buyer`: wajib `header['x-device-id'] === user.bound_device_id` (`403 ERR_DEVICE_MISMATCH`).
- Tambahan middleware `requireOwner`: memastikan `req.user.role === 'owner'`, selain itu tolak `403 ERR_FORBIDDEN_OWNER_ONLY`.
