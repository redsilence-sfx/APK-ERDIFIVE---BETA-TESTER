# BAB 2.3 — Spesifikasi Dashboard Owner & Pop-up Information

Seluruh endpoint modul ini dilindungi oleh `requireActiveAuth` + `requireOwner`.

## 1. Empat Modul Wajib Dashboard Owner
### A. Manajemen Blacklist & Unblacklist User
- Melihat daftar seluruh pembeli (`active`, `expired`, `blacklisted`) beserta sisa waktu aktif dan perangkat terikat.
- **Blacklist Manual:** Owner bisa langsung memblokir akun + `bound_device_id` pembeli -> memicu Force Logout real-time.
- **Unblacklist + Perpanjang Akses:** Owner membuka blokir akun & perangkat, sekaligus memilih durasi aktif baru (`1minggu` / `1bulan`) serta opsi `reset_device` bila pembeli ganti HP.

### B. Manajemen Sender Khusus Owner & Sender Global
- **Sender Only Owner (`scope = 'owner_only'`):**
  - Ditambahkan lewat Dashboard Owner (Pairing Code / QR).
  - Disembunyikan 100% dari API list sender dan pengiriman milik `buyer`.
- **Sender Global (`scope = 'global'`):**
  - Ditambahkan lewat Dashboard Owner.
  - Otomatis tampil pada daftar pilihan sender di aplikasi seluruh pembeli berstatus `active`.

### C. Monitoring Aktivitas Pembeli & Statistik Owner
- **Statistik Ringkas (untuk Layar 5 Statistik Owner):**
  - Total User Aktif, Total User Expired, **Total User di-Blacklist**.
  - Total **Sender Global** (Connected vs Offline) & Sender Personal.
  - Total pesan salam terkirim (`7d / 15d / 30d`), grafik harian untuk spline chart, serta persentase rasio sukses pengiriman.
- **Feed Aktivitas Pembeli:**
  - Daftar log `message_jobs` terbaru berisi: `username` pembeli, tipe sender (`global`/`personal`), `target_number`, `repeat_count` (jumlah pesan), `delay_value + delay_unit` (durasi yang dimasukkan pembeli), status pengiriman, dan waktu.

### D. Pop-up Information (Broadcast ke Semua Pembeli)
- Owner mengisi `title`, `body` (bisa langsung paste dari draft teks yang dikirim Bot Telegram saat error), `severity` (`info` | `warning` | `error`), dan status `is_active`.
- Begitu disimpan dengan `is_active = TRUE`:
  - Aplikasi Flutter seluruh pembeli menangkap event **Supabase Realtime** pada tabel `announcements` (dan juga mengecek saat app dibuka via `GET /api/announcements/active`).
  - Seketika menampilkan **Modal Pop-up Information** modern di layar pembeli sampai Owner menonaktifkannya atau pembeli menekan tombol mengerti.
