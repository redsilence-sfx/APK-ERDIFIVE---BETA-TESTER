# ROADMAP EKSEKUSI `erdifive` (FULL MODULAR BAB 1 – BAB 3)

Santai bro, seluruh spesifikasi dari Bab 1 sampai Bab 4 sudah dirapikan secara modular di dalam folder ini. Kamu tinggal ikuti **5 langkah berurutan** di bawah ini dari awal sampai aplikasi jalan di lokal.

---

## Langkah 1 — Ekstrak & Siapkan Aset Gambar
1. Ekstrak seluruh isi ZIP ini ke satu folder proyek di laptop (misal: `C:\dev\erdifive`).
2. Simpan 2 aset gambar 4K yang sudah dibuat (Welcome Background & Carousel Card) ke folder:
   - `mobile_app/assets/images/welcome_bg.png`
   - `mobile_app/assets/images/carousel_card_1.png`
   *(Folder `mobile_app/` akan dibuat otomatis oleh Antigravity di Langkah 4, atau bisa kamu buat sekarang juga).*

---

## Langkah 2 — Setup Database Supabase (Cukup 1x Paste!)
1. Buat project gratis di [supabase.com](https://supabase.com) dengan nama `erdifive`.
2. Buka **SQL Editor -> New Query**.
3. Copy-paste seluruh isi file `database/00_RUN_ALL_IN_SUPABASE.sql`, lalu klik **Run**.
4. Masuk ke **Project Settings -> API**, lalu catat:
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `SUPABASE_ANON_KEY`

---

## Langkah 3 — Generate Desain UI/UX di Google Stitch (Tugas Utama Kamu)
1. Buka file `design_stitch/PANDUAN_UPLOAD_FOTO_STITCH.md` untuk melihat **daftar pasti foto mana saja** yang wajib dilampirkan.
2. Buka file `design_stitch/PROMPT_GOOGLE_STITCH_FINAL.md`, lalu copy-paste ke **Google Stitch** bersama foto referensinya.
3. Simpan hasil export **HTML/CSS + screenshot** tiap layar dari Google Stitch ke dalam folder:
   - `design_stitch/screens/`

---

## Langkah 4 — Siapkan Token Bot Telegram Aman
1. Buka `@BotFather` di Telegram -> klik **Revoke current token** (jika token lama pernah tersebar di chat), lalu salin token baru.
2. Pastikan Telegram ID Owner kamu sudah siap untuk dimasukkan ke file `backend_bot/.env` nanti.

---

## Langkah 5 — Eksekusi Bertahap di Antigravity (Cukup Copy-Paste 4 Prompt)
Buka folder `C:\dev\erdifive` di **Antigravity IDE**, lalu kirim isi 4 file ini **satu per satu secara berurutan** (tunggu satu tahap selesai & lulus verifikasi sebelum lanjut ke tahap berikutnya):

1. `prompts_antigravity/00_INSTALL_SKILLS_ANTIGRAVITY.md` *(pasang `anti-slop` + verifikasi `flutter` & `/ponytail`)*
2. `prompts_antigravity/01_EKSEKUSI_BAB1_AUTH_CORE.md` *(bangun Auth, Device Lock, Auto-Expiry, Blacklist, Bot `/create_key`)*
3. `prompts_antigravity/02_EKSEKUSI_BAB2_BAILEYS_OWNER.md` *(bangun Baileys `rennshit` anti-disconnect, Dashboard Owner API, Global/Owner Sender, Auto-Error Reporter, Pop-up Info)*
4. `prompts_antigravity/03_EKSEKUSI_BAB3_FLUTTER_STITCH_UI.md` *(porting 1:1 hasil Stitch ke Flutter + Soft Matte Dark Mode + Dual Navbar Liquid Glass & Curved Arc + Aset)*
