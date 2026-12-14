# BAB 1.1 — PRD & Model Bisnis (`erdifive`)

## 1. Identitas Produk
- **Nama Aplikasi:** `erdifive`
- **Fungsi Inti:** Aplikasi mobile untuk mengirimkan pesan salam teks biasa ke nomor WhatsApp target melalui koneksi multi-sender berbasis `github:rennshit/baileys`.
- **Mode Pengembangan Awal:** Berjalan di **lokal** (`backend_bot` Node.js di laptop, `mobile_app` Flutter di emulator/HP fisik/Chrome), terhubung ke **Supabase Cloud Free Tier**, dan strukturnya tetap siap dipindah ke panel **Pterodactyl** kapan saja.

## 2. Role & Paket Akses Berbayar
Tidak ada registrasi publik. Pembeli membayar secara manual kepada Owner, lalu Owner membuat akun lewat Bot Telegram.

| Paket | Harga | Durasi Aktif | Format Command Bot |
| :--- | :--- | :--- | :--- |
| **Mingguan** | Rp15.000 | 7 hari (`168 jam`) | `/create_key @antoo,1minggu` |
| **Bulanan** | Rp30.000 | 30 hari (`720 jam`) | `/create_key @antoo,1bulan` |

## 3. Output Bot Telegram saat Pembuatan Akun
Setelah Owner menjalankan `/create_key`, bot langsung membalas pesan siap kirim ke pembeli berisi:
- **Username** (huruf kecil tanpa `@`)
- **Password** (acak 10 karakter, di-hash `bcrypt` di database)
- **Paket & Tanggal/Jam Expired (WIB)**

## 4. Ringkasan Hak Akses Role
- **`owner`:** Tidak pernah expired, akses penuh ke Dashboard Owner, Statistik Owner, Sender Owner-Only, Sender Global, Blacklist/Unblacklist, dan Broadcast Pop-up Information.
- **`buyer`:** Terikat 1 perangkat (*Device Lock*), dibatasi masa aktif paket, hanya dapat memakai Sender Pribadi (yang dia tambahkan) atau Sender Global, maksimal 4 pesan per pengiriman, otomatis menerima Pop-up Information dari Owner.
