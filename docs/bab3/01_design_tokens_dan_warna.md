# BAB 3.1 — Design Tokens, Palet Soft Matte Dark & Ikon Iconify

Seluruh kode Flutter wajib memakai token warna dari `DESIGN.md` (disimpan di `lib/core/theme/app_colors.dart`, `app_typography.dart`, `app_theme.dart`). Dilarang menulis warna hex langsung (*hardcode*) di dalam halaman/widget.

## Daftar Ikon Iconify Phosphor (`ph:`)
Di Flutter, gunakan package `phosphor_flutter` (atau `iconify_flutter` dengan koleksi `Ph`) agar bentuk ikon 100% seragam dengan hasil Google Stitch:

| Fungsi / Tab | Ikon Outline (Non-Aktif) | Ikon Fill (Aktif) |
| :--- | :--- | :--- |
| **Home** | `ph:house` | `ph:house-fill` |
| **Kirim Pesan** | `ph:paper-plane-tilt` | `ph:paper-plane-tilt-fill` |
| **Sender / Pairing** | `ph:device-mobile` | `ph:device-mobile-fill` |
| **Owner Panel / Statistik** | `ph:chart-line-up` / `ph:shield-check` | `ph:chart-line-up-fill` / `ph:shield-check-fill` |
| **Settings / Navbar Mode** | `ph:sliders-horizontal` | `ph:sliders-horizontal-fill` |
| **Aksi Pendukung** | `ph:bell`, `ph:plus`, `ph:minus`, `ph:qr-code`, `ph:check-circle-fill`, `ph:trash`, `ph:eye`, `ph:eye-slash`, `ph:megaphone`, `ph:prohibit`, `ph:sign-out`, `ph:sparkle` | — |
