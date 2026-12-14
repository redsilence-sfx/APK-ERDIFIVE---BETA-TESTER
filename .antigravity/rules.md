# Antigravity Workspace Rules — `erdifive`

1. **Arsitektur Modular Ketat (Wajib):**
   - Dilarang menumpuk seluruh logika dalam 1 file besar.
   - Backend (`backend_bot/`): pisahkan berdasarkan domain (`config/`, `middleware/`, `modules/auth/`, `modules/baileys/`, `modules/messages/`, `modules/owner/`, `modules/telegram/`, `modules/errors/`, `jobs/`).
   - Frontend (`mobile_app/`): wajib struktur **Feature-First** (`lib/core/` + `lib/features/<fitur>/{data,domain,presentation}/`). Target maksimal ~250–300 baris per file; pecah widget/service besar menjadi sub-modul bersih.
2. **Skill & Kualitas Kode:**
   - Selalu terapkan prinsip `/ponytail`: solusi paling ramping, presisi, tanpa over-engineering, namun tetap ketat pada validasi backend, keamanan, dan error handling.
   - Untuk seluruh pekerjaan UI Flutter (Bab 3), wajib merujuk `DESIGN.md`, hasil export `design_stitch/screens/`, dan aturan `anti-slop` (`antislop-pixel`, `antislop-ui`, `antislop-layoutmobile`, `antislop-human`).
3. **Aturan Token & Kebersihan Workspace:**
   - DILARANG membuat file `.md` atau `.txt` laporan/ringkasan setelah menyelesaikan tugas. Tampilkan laporan status singkat langsung di chat.
   - DILARANG menanam (hardcode) token Telegram, JWT secret, atau Supabase key di dalam source code. Semua rahasia wajib lewat `.env` / `--dart-define`.
4. **Bahasa UI & Kredibilitas:**
   - Seluruh copywriting antarmuka pengguna menggunakan Bahasa Indonesia yang natural, singkat, dan modern.
   - Validasi batas pesan (`1..4`), status expired, device lock, dan hak akses Owner wajib diverifikasi di Backend (bukan hanya di sisi Flutter).
