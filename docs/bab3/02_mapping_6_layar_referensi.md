# BAB 3.2 — Pemetaan Detail 6 Layar Referensi Foto ke `erdifive`

Semua 6 layar memakai **Full Soft Matte Dark Mode** (`#0D0F12` canvas, `#16181D` card).

## Layar 1 — Welcome Onboarding -> Login (Ref: Foto 1 GoMart)
- **Welcome Screen:** Background aset `assets/images/welcome_bg.png` di bagian atas yang memudar halus (*bottom blur fade*) ke `#0D0F12`. Bagian bawah berisi judul tebal **"Welcome to erdifive"**, subjudul 2 baris, dan tombol pill full-width **"Next"**.
- **Login Screen (setelah klik Next):** Form minimalis `Username` & `Password` (toggle `ph:eye`), tombol pill **"Login"**, info status Device Lock singkat, serta penanganan dialog error `ERR_DEVICE_MISMATCH` / `ERR_ACCOUNT_BLACKLISTED`.

## Layar 2 — Home Utama (Ref: Foto 2 Dark Fintech + Liquid Glass Navbar)
- Top bar: sapaan kiri atas (*"Halo, @username"*), tombol ganti Mode Navbar (`ph:layout` / `ph:sliders-horizontal`) + lonceng notifikasi (`ph:bell`) di kanan atas.
- **Hero Carousel Card (menggantikan posisi angka dolar `$25,362.36`):** Slider kartu horizontal bergaya futuristik menggunakan aset `assets/images/carousel_card_1.png` dengan overlay info singkat status sistem `erdifive` & indikator titik halus.
- **3 Tombol Aksi Pill Sejajar:** `Kirim`, `Add Sender`, `Riwayat`.
- **2 Kartu Bento Sejajar:** Kiri (**Sender Aktif** dengan ikon badge soft amber/sapphire), Kanan (**Sisa Masa Aktif** paket dalam hari/jam).
- **Grafik Aktivitas Bawah:** Filter `7d | 15d | 30d` + bar chart minimalis jumlah pesan terkirim yang terlihat memendar lembut di balik **Apple Liquid Glass Navbar**.

## Layar 3 — Dashboard Owner (Ref: Foto 3 Dark Obsidian Wallet)
*(Hanya muncul & bisa diakses jika `role == 'owner'`)*
- Top bar: Avatar Owner + Search Bar (`Cari username pembeli...`) + ikon aksi cepat.
- **Kartu Utama Besar (Metallic Dark Card):** Judul `"Owner Control"`, ringkasan jumlah user aktif & sender online, tombol `+` di kanan atas untuk tambah sender cepat.
- **2 Kartu Bento Sejajar:** Kiri (**Aktivitas Pembeli** dengan bar proporsi warna soft), Kanan (**Daftar Blacklist** dengan badge angka/status).
- **Baris Kontrol Cepat:** Kiri 2 tombol kotak bertumpuk (`QR Pairing` & `+ Add`), kanan 2 kartu sejajar (**Sender Only Owner** & **Sender Global**).
- **Banner Lebar Bawah:** **"Pop-up Information"** + tombol pill **"Buat Pengumuman"** untuk broadcast info gangguan ke semua pembeli.

## Layar 4 — Pengaturan & Kirim Pesan Salam (Ref: Foto 4 Dark Stacked Settings)
- **Kartu Ringkasan 3 Kolom di Atas:** `Maks 4 Pesan` | `Durasi Aktif` | `Tipe Sender`.
- **Kartu Pilih Jumlah Pesan:** 4 pilihan bulat/pill horizontal (`1x`, `2x`, `3x`, `4x`) dengan highlight cincin/isi `Muted iOS Sapphire (#5878D8)`.
- **Kartu Pemilihan Mode Sender (3 Kotak Berikon Sejajar):** `Sender Pribadi` | `Sender Global` | `Owner Only` *(kotak Owner Only hanya aktif/tampil untuk Owner)* + dropdown pilih nomor sender aktif.
- **Kartu Toggle Opsi:** Switch pengaktifan preset salam otomatis / konfirmasi cepat.
- **Kartu Konfigurasi Detail:**
  - Input **Nomor Target WhatsApp** (`628xxx`).
  - Stepper **`-` | `jumlah` | `+`** (dikunci `min: 1, max: 4`).
  - Baris **Durasi Pengiriman** (angka + pill toggle `Detik` | `Menit`).
  - Baris **Model Pesan Ucapan** (pilihan preset salam singkat / custom teks).
- Tombol pill utama **"Kirim Pesan Salam"** -> setelah API membalas `200`, tampilkan **Popup Modal `Success`** dengan ikon `ph:check-circle-fill` (`#5EA884`).

## Layar 5 — Statistik & Monitoring Owner (Ref: Foto 5 Analytics — Adapted to Soft Matte Dark)
*(Hanya untuk `role == 'owner'`)*
- Header tanggal + filter tab (`Overview` | `Aktivitas`).
- **Kartu Ringkasan Atas:** Total statistik + **2 Circular Progress Ring** (rasio User Aktif vs Blacklist & rasio Sender Global Online) + tombol pill **"Kelola Blacklist"**.
- **Gauge Setengah Lingkaran Besar:** Menampilkan persentase kesehatan sistem / total pengiriman sukses hari ini.
- **Kartu Spline Line Chart Halus:** Grafik tren aktivitas pembeli dengan tooltip pill melayang.
- **Daftar Log Aktivitas Pembeli:** Menampilkan nama pembeli, jumlah pesan yang dikirim (`1x–4x`), dan durasi yang dimasukkan (`10 detik`, `2 menit`, dll.) + tombol cepat **"Buat Pop-up Info"**.

## Layar 6 — Mode Navbar ke-2 (Ref: Foto 6 Curved Radial Arc)
- Detail lengkap pada `03_dual_navbar_liquid_glass_dan_arc.md`.
