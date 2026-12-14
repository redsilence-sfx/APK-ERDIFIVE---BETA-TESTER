# PANDUAN PASTI: FOTO YANG HARUS DILAMPIRKAN KE GOOGLE STITCH

Biar hasil desain Google Stitch 100% mirip referensi dan tidak melenceng, ikuti daftar foto berikut saat memasukkan prompt dari `PROMPT_GOOGLE_STITCH_FINAL.md`:

## A. Jika Google Stitch Mendukung Upload Banyak Foto Sekaligus
Lampirkan **8 gambar ini** (6 foto referensi layout dari Bab 3 + 2 aset 4K yang sudah dibuat):
1. **Foto 1 (GoMart Welcome)** -> Referensi layout **Layar 1 (Welcome Onboarding)**
2. **Foto 2 (Dark Fintech `$25,362` + Liquid Glass Navbar)** -> Referensi layout **Layar 2 (Home)** & **Apple Liquid Glass Navbar (Mode 1)**
3. **Foto 3 (Dark Obsidian Wallet `Josh Hill`)** -> Referensi layout **Layar 3 (Dashboard Owner)**
4. **Foto 4 (Dark Stacked Settings `Customize. Focus. Achieve.`)** -> Referensi layout **Layar 4 (Pengaturan Kirim Pesan)**
5. **Foto 5 (Analytics `Adom Shafi` + Gauge 35% + Spline Chart)** -> Referensi layout **Layar 5 (Statistik Owner)** *(diubah ke Soft Matte Dark Mode)*
6. **Foto 6 (Curved Radial Arc `Выберите жанр`)** -> Referensi layout **Layar 6 (Curved Arc Navbar Mode 2)**
7. **Aset `welcome_bg.png`** (gambar vertikal kaca/obsidian fade gelap) -> Background **Layar 1 (Welcome)**
8. **Aset `carousel_card_1.png`** (gambar horizontal prisma kaca futuristik) -> Banner **Carousel Card Layar 2 (Home)**

## B. Jika Google Stitch Hanya Bisa Upload 1–2 Foto per Generate (PALING DISARANKAN & HASIL PALING AKURAT!)
Generate **per layar** menggunakan bagian prompt masing-masing di `PROMPT_GOOGLE_STITCH_FINAL.md`:
- **Generate 1 (Welcome & Login):** Upload **Foto 1 (GoMart)** + **`welcome_bg.png`**
- **Generate 2 (Home + Liquid Glass Navbar):** Upload **Foto 2 (Dark Fintech)** + **`carousel_card_1.png`**
- **Generate 3 (Dashboard Owner):** Upload **Foto 3 (Dark Wallet)**
- **Generate 4 (Kirim Pesan + Popup Success):** Upload **Foto 4 (Dark Settings)**
- **Generate 5 (Statistik Owner):** Upload **Foto 5 (Analytics Gauge/Spline)**
- **Generate 6 (Curved Arc Navbar + Switcher):** Upload **Foto 6 (Curved Radial Arc)** + **Foto 2 (untuk preview kecil Liquid Glass)**

## C. Cara Menyimpan Hasil dari Google Stitch
Setiap selesai generate 1 layar di Stitch:
1. Export **HTML/CSS** dan simpan ke `design_stitch/screens/screen_1_welcome.html`, `screen_2_home.html`, dst.
2. Simpan juga **screenshot PNG/JPG**-nya ke `design_stitch/screens/screen_1_welcome.png`, `screen_2_home.png`, dst.
3. Setelah semua 6 layar tersimpan, barulah jalankan `prompts_antigravity/03_EKSEKUSI_BAB3_FLUTTER_STITCH_UI.md` di Antigravity.
