# PROMPT ANTIGRAVITY 03 — Eksekusi BAB 3 (Porting 1:1 Hasil Google Stitch ke Flutter + Dual Navbar)

Jalankan prompt ini SETELAH hasil HTML/CSS + screenshot dari Google Stitch tersimpan di `design_stitch/screens/` dan aset gambar (`welcome_bg.png`, `carousel_card_1.png`) ada di `mobile_app/assets/images/`:

```text
Sekarang kita masuk **BAB 3 proyek `erdifive`**: membangun seluruh antarmuka UI/UX Flutter secara 1:1 presisi berdasarkan hasil Google Stitch dan Design System kita.

### Skill & Dokumen Wajib Aktif
- Aktifkan skill: `flutter`, `/ponytail`, `antislop`, `antislop-pixel`, `antislop-ui`, `antislop-layoutmobile`, `antislop-human`, `antislop-copywriting`.
- Baca seluruh acuan ini sebelum menulis widget:
  - `.antigravity/rules.md`
  - `DESIGN.md`
  - `docs/bab3/01_design_tokens_dan_warna.md`
  - `docs/bab3/02_mapping_6_layar_referensi.md`
  - `docs/bab3/03_dual_navbar_liquid_glass_dan_arc.md`
  - `docs/bab3/04_struktur_modular_flutter.md`
  - Seluruh file HTML/CSS & screenshot di `design_stitch/screens/`

### Aturan Eksekusi Ketat
- Ekstrak nilai exact (warna, font, radius, spacing, blur) dari `design_stitch/screens/` dan `DESIGN.md` ke `lib/core/theme/` terlebih dahulu (`app_colors.dart`, `app_typography.dart`, `app_theme.dart`). Dilarang hardcode warna di dalam halaman.
- Seluruh 6 layar WAJIB menggunakan **Soft Matte Dark Mode** yang seragam — KECUALI Floating Bottom Navbar Mode 1 yang wajib memakai **Apple iOS Liquid Glass** transparan blur (`BackdropFilter` + specular rim, BUKAN bar hitam solid).
- Gunakan ikon **Phosphor (`ph:`)** (`phosphor_flutter`) di seluruh navbar dan UI.
- Pisahkan setiap layar & komponen besar secara modular sesuai `docs/bab3/04_struktur_modular_flutter.md`.
- DILARANG membuat file `.md`/`.txt` ringkasan setelah selesai.

### Deliverable BAB 3 (Bangun & Hubungkan ke Provider Bab 1–2)
1. **Core Theme & Dual-Mode Navigation (`lib/core/widgets/`):**
   - `liquid_glass_navbar.dart` (Mode 1 — Apple iOS Liquid Glass translucent capsule, active white circle, sapphire center CTA).
   - `curved_arc_navbar.dart` (Mode 2 — Curved Radial Arc overlay dengan CustomPainter arc & soft lavender `#C4BBE8` active pill).
   - `navbar_switcher_sheet.dart` (Modal preview 2 gaya navbar berdampingan, tersimpan di `shared_preferences`).
   - `app_shell_scaffold.dart` + `announcement_popup.dart` (otomatis muncul saat Owner broadcast Pop-up Information).
2. **6 Layar Lengkap Terhubung Backend:**
   - **Layar 1 (`onboarding` & `auth`):** `WelcomeScreen` (pakai `assets/images/welcome_bg.png` + bottom blur fade + tombol `Next`) -> `LoginScreen`.
   - **Layar 2 (`home`):** `HomeScreen` dengan **Futuristic Carousel Card** (`assets/images/carousel_card_1.png`), 3 tombol aksi pill, 2 kartu bento (`Sender Aktif` & `Sisa Masa Aktif`), grafik aktivitas (`7d|15d|30d`), dan ikon Navbar Switcher.
   - **Layar 3 (`owner_dashboard`):** `OwnerDashboardScreen` (khusus `role == 'owner'`: Search pembeli, kartu kontrol utama, Bento Aktivitas & Blacklist, tombol QR/+ cepat, kartu `Sender Only Owner` & `Sender Global`, banner `Pop-up Information` + modal pembuat pop-up & kelola blacklist).
   - **Layar 4 (`composer` & `sender`):** `MessageComposerScreen` (kartu ringkasan 3 kolom, pilih jumlah pesan `1x–4x`, pilih sumber sender 3 kotak `Pribadi | Global | Owner Only`, toggle template, stepper `- / +`, durasi `Detik/Menit`, model pesan salam, **Popup Modal `Success`**) + `AddSenderPairingSheet` (Pairing Code 8 digit & QR).
   - **Layar 5 (`owner_stats`):** `OwnerStatsScreen` dalam Soft Matte Dark Mode (2 circular progress rings, semi-circular arc gauge besar, spline chart interaktif, dan daftar monitor aktivitas pembeli).

### Verifikasi & Delivery Gate
- Jalankan `flutter pub get`, `flutter analyze`, dan cek responsivitas mobile (tanpa `RenderFlex overflow`).
- Tampilkan hasil audit singkat **anti-slop Delivery Gate (PASS/FAIL)** langsung di chat beserta perintah `flutter run` untuk preview lokal.
```
