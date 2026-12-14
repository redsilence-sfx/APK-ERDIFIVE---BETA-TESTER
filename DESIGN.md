# DESIGN.md — Master Design System `erdifive` (Single Source of Truth)

Dokumen ini menjadi acuan wajib bagi **Flutter `ThemeData`**, seluruh 6 layar `erdifive`, dan skill **`anti-slop`** agar antarmuka konsisten, modern, kalem, dan 100% bebas AI-slop.

## 1. Tema Visual Utama
- **Mode:** Full **True Monochrome Matte Dark** (seluruh layar konsisten gelap matte monokrom; tanpa aksen biru `#5878D8`).
- **Larangan Keras:** Dilarang menggunakan aksen biru lama `#5878D8`, hitam pekat `#000000` untuk canvas, warna neon mencolok, gradasi pelangi, shadow berat, atau font dekoratif berlebihan.

## 2. Palet Warna Resmi (Exact Tokens — True Monochrome Matte Dark)
| Token | Hex / RGBA | Peran |
| :--- | :--- | :--- |
| `bgCanvas` | `#0D0E10` | Latar belakang utama seluruh layar |
| `surfaceCard` | `#16171A` | Permukaan kartu utama, bento, panel form (`border: 1px solid rgba(255,255,255,0.06)`) |
| `surfaceElevated` | `#202126` | Kolom input, tombol sekunder, latar stepper `- / +`, pill sekunder |
| `borderHairline` | `rgba(255, 255, 255, 0.06)` | Garis tepi `1px` pemisah halus antar kartu |
| `textPrimary` | `#F5F6F8` | Judul, angka KPI, teks utama, CTA & highlight aktif (Crisp Soft White) |
| `textSecondary` | `#8E929B` | Subjudul, label, deskripsi |
| `textMuted` | `#5F636D` | Placeholder dan ikon sekunder non-aktif |
| `accentLavender` | `#DCC8FA` | Soft Lavender **KHUSUS** untuk Navbar Mode 2 (Curved Radial Arc) |
| `statusSuccess` | `#5FA882` *(bg `rgba(95,168,130,0.14)`)* | Mikro-aksen khusus titik sender connected & centang Popup Success |
| `statusWarning` | `#D4A359` *(bg `rgba(212,163,89,0.14)`)* | Sisa masa aktif paket menipis / reconnecting |
| `statusDanger` | `#C86D6D` *(bg `rgba(200,109,109,0.14)`)* | Mikro-aksen khusus status blacklist / sender offline / error / logout |

## 3. Token Dual-Mode Navbar
### Mode 1 — Expanding-Pill Matte Black (Default)
- **Shape:** Kapsul melayang `#060608`, `border-radius: 999px`, tinggi `64px`, horizontal inset `20px`, bottom margin `20px`.
- **Border:** `1px solid rgba(255, 255, 255, 0.09)`.
- **Tab Aktif:** Melebar (*animated expanding pill*) menjadi kapsul dalam `#202125` berisi ikon **solid putih (`#FFFFFF`)** (`solar:*-bold`) + teks label putih (`#FFFFFF`).
- **Tab Non-Aktif:** Hanya ikon **outline tipis putih (`#EAECEF`)** (`solar:*-linear`) tanpa teks label dan tanpa background pill.

### Mode 2 — Curved Radial Arc Navigation
- Trigger pill / orb mengambang elegan di sudut kanan bawah saat Mode 2 aktif.
- Overlay gelap `#0D0E10` + blur halus dengan garis lengkung radial di sisi kanan.
- Item terpilih di puncak lengkungan memakai pill **Soft Lavender (`#DCC8FA`)** dengan ikon & teks gelap `#0D0E10`.

## 4. Tipografi & Geometri
- **Font Family:** `Plus Jakarta Sans` (utama) dengan fallback `Inter`.
- **Skala Teks:** Display `28px Bold`, Screen Title `22px SemiBold`, Section `16px SemiBold`, Body `14px Regular`, Micro `12px Medium`.
- **Radius:** Card `22px`, Input `14px` (height `52px`), Pill CTA `999px` (height `52px`), Modal/Popup `26px`.
- **Grid:** Horizontal screen padding `20px`, vertical rhythm `16px`.

## 5. Sistem Ikon (Iconify — Solar `solar:`)
Seluruh ikon menggunakan keluarga **Iconify Solar (`solar:`)**:
- Varian **`-linear`** (outline) untuk tab/status non-aktif.
- Varian **`-bold`** (solid) untuk tab/status aktif.

## 6. Hukum UI/UX Terapan
- **Miller's Law:** Maksimal 2 kartu bento sejajar per baris, maksimal 5 slot ikon pada navbar.
- **Fitts's Law:** Tinggi tombol primer `52px`, tap target ikon/chip minimal `44x44px`.
- **Hick's Law:** Jumlah pesan dikunci ke 4 pilihan (`1x`–`4x`), satuan durasi 2 pilihan (`Detik` | `Menit`), mode sender 3 kartu jelas (`Pribadi` | `Global` | `Owner Only`).
- **Visibility of System Status:** Status koneksi sender & sisa masa aktif selalu terlihat jelas tanpa sub-menu tersembunyi.
