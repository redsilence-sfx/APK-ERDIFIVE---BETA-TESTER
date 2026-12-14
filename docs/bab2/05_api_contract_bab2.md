# BAB 2.5 — Kontrak REST API BAB 2 (Sender, Pesan, Owner, Pop-up & Error)

## A. Endpoint Pembeli & Umum (`requireActiveAuth`)
| Method | Endpoint | Fungsi |
| :--- | :--- | :--- |
| `GET` | `/api/dashboard/home` | Data Home: jumlah sender aktif, sisa masa aktif, grafik pengiriman (`?range=7d\|15d\|30d`), riwayat terbaru |
| `GET` | `/api/senders` | List sender yang boleh dipakai user (buyer: `personal` miliknya + `global`; owner: semua termasuk `owner_only`) |
| `POST` | `/api/senders/pair` | Tambah sender baru (`phone_number`, `label`, `scope`). Scope `global`/`owner_only` ditolak jika bukan Owner. Kembalikan `pairing_code` & `qr` |
| `DELETE` | `/api/senders/:id` | Putus & hapus sender (buyer hanya boleh hapus `personal` miliknya) |
| `GET` | `/api/messages/presets` | Daftar model pesan salam singkat siap pakai |
| `POST` | `/api/messages/send` | Kirim pesan salam (`sender_id`, `target_number`, `greeting_text`, `repeat_count: 1..4`, `delay_value`, `delay_unit: seconds\|minutes`). Kembalikan `200` -> Flutter tampilkan Popup `Success` |
| `GET` | `/api/messages/history` | Riwayat pengiriman milik user login |
| `GET` | `/api/announcements/active` | Ambil Pop-up Information aktif terbaru dari Owner |
| `POST` | `/api/errors/report` | Kirim laporan error/crash dari Flutter app -> diteruskan ke `error_logs` & Bot Telegram |

## B. Endpoint Khusus Owner (`requireActiveAuth` + `requireOwner`)
| Method | Endpoint | Fungsi |
| :--- | :--- | :--- |
| `GET` | `/api/owner/overview` | Data Dashboard Owner (total user, blacklist, sender owner/global, pengumuman aktif) |
| `GET` | `/api/owner/stats` | Data Layar Statistik Owner (rasio blacklist, sender global, aktivitas pembeli, data spline chart) |
| `GET` | `/api/owner/users` | Daftar seluruh pembeli (`?status=all\|active\|expired\|blacklisted&q=search`) |
| `POST` | `/api/owner/users/:id/blacklist` | Blacklist permanen user + perangkatnya |
| `POST` | `/api/owner/users/:id/unblacklist` | Buka blacklist + perpanjang paket (`package_type: 1minggu\|1bulan`, `reset_device: bool`) |
| `GET` | `/api/owner/activities` | Pantau detail aktivitas pembeli (jumlah pesan dikirim, durasi yang dimasukkan, sender, waktu) |
| `GET` | `/api/owner/announcements` | Daftar semua pengumuman Pop-up Information |
| `POST` | `/api/owner/announcements` | Buat & aktifkan Pop-up Information baru untuk semua pembeli |
| `PATCH` | `/api/owner/announcements/:id` | Edit / matikan Pop-up Information |
