# BAB 3.3 — Sistem Dual-Mode Navbar + Live Preview Switcher

Aplikasi `erdifive` menyediakan **2 mode navigasi** yang bisa diganti kapan saja oleh user dengan pratinjau langsung. Preferensi disimpan secara persisten di perangkat (`shared_preferences` / `flutter_secure_storage`).

## 1. Mode 1 — Apple / iOS Liquid Glass Floating Bottom Bar (Default)
- Meniru persis referensi **Foto 2**:
  - Kapsul melayang (`border-radius: 999px`, tinggi `66px`) di bagian bawah layar.
  - **Bukan warna hitam pekat**, melainkan efek kaca bening iOS: `BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24))` dengan gradient transparan `rgba(255,255,255,0.22)` -> `rgba(225,232,248,0.10)` dan *specular rim* border `1px`.
  - Isi 5 slot ikon `ph:`:
    - Tab aktif dibungkus lingkaran `#F4F6FA` dengan ikon gelap `#14161A`.
    - Tombol tengah berbentuk lingkaran `#5878D8` (*Muted iOS Sapphire*) untuk akses cepat ke layar **Kirim Pesan**.
    - Tab lainnya memakai ikon putih semi-transparan `rgba(241,243,246,0.78)`.
  - Untuk `buyer`: `Home`, `Sender`, `[Kirim]`, `Riwayat`, `Navbar/Settings`.
  - Untuk `owner`: `Home`, `Owner`, `[Kirim]`, `Statistik`, `Navbar/Settings`.

## 2. Mode 2 — Curved Radial Arc Navigation
- Meniru persis referensi **Foto 6**:
  - Ketika Mode 2 aktif, bottom bar disembunyikan dan digantikan oleh **Floating Glass Trigger Orb** elegan di sisi kanan bawah.
  - Saat diketuk (atau di-swipe dari tepi kanan), muncul overlay layar penuh berlatar `#0D0F12` dengan blur latar lembut:
    - Sisi kiri atas: Judul **"Navigasi"** + subjudul singkat peran user.
    - Sisi kanan: Garis lengkung halus (*CustomPainter arc*) dengan deretan menu tersusun mengikuti kurva.
    - Item yang sedang fokus/terpilih berada di puncak lengkungan dengan **pill `Soft Mist Lavender (#C4BBE8)`** + ikon gelap + penanda garis kecil di atas lengkungan.
    - Tombol pill bawah **"Lanjutkan"** atau langsung berpindah halaman saat item diketuk.

## 3. Fitur Preview & Pemilih 2 Tipe Navbar (Navbar Mode Switcher)
- Dapat dibuka lewat **ikon khusus di pojok kanan atas Home** maupun dari halaman Settings.
- Membuka **Bottom Sheet / Modal Review** dengan 2 kartu pratinjau visual (*mini live mockup card*) berdampingan:
  1. **Kartu 1 — Liquid Glass Dock (iOS Style):** Menampilkan mini preview kapsul kaca blur di bawah.
  2. **Kartu 2 — Curved Radial Arc (Futuristic):** Menampilkan mini preview menu lengkung samping.
- Mengetuk salah satu kartu langsung memberi border aktif `#5878D8` dan menerapkan perubahan navbar secara instan ke seluruh aplikasi.
