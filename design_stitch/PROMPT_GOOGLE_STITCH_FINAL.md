# PROMPT FINAL GOOGLE STITCH — `erdifive` (FULL SOFT MATTE DARK + iOS LIQUID GLASS)

> **Tips:** Jika ingin hasil paling tajam dan tidak campur aduk, jalankan per layar dengan selalu menyertakan **BAGIAN A (Global Design System)** + **1 blok layar dari BAGIAN B**, sambil melampirkan foto referensi sesuai `PANDUAN_UPLOAD_FOTO_STITCH.md`.

---

## BAGIAN A — GLOBAL DESIGN SYSTEM (SELALU SERTAKAN)

```markdown
# UI/UX Master Specification — `erdifive` Mobile App (390x844 Viewport)

## Reference Image Rules (STRICT)
- Follow the attached reference images **EXACTLY** for layout structure, component proportions, rounded geometry, card hierarchy, and Apple iOS Liquid Glass translucency.
- **DO NOT** copy any original domain text (no "GoMart", no dollar balances, no "Josh Hill", no Russian text, no real estate or e-commerce content).
- All UI text must be clean, concise, modern **Bahasa Indonesia** for the app **`erdifive`** (a paid WhatsApp greeting sender & owner control ecosystem).

## Strict Soft Matte Dark Palette (Anti AI-Slop)
- **Strictly Avoid:** Pure harsh `#000000`, oversaturated neon glow, rainbow gradients, flashy clutter, or random light-mode white screens. ALL 6 screens MUST share one cohesive Soft Matte Dark palette.
- **Exact Hex & RGBA Tokens:**
  - Main Canvas Background: `#0D0F12` (Soft Obsidian)
  - Card / Panel Surface: `#16181D` (Matte Graphite)
  - Input / Secondary Button / Stepper Surface: `#1F2229` (Soft Slate Charcoal)
  - Hairline Border: `1px solid rgba(255, 255, 255, 0.07)`
  - Primary Text: `#F1F3F6` (Soft Cloud White)
  - Secondary Text: `#9CA3AF` (Muted Silver)
  - Muted Text / Placeholder: `#636A75` (Dim Ash)
  - Primary Accent: `#5878D8` (Muted iOS Sapphire — calm blue, not neon)
  - Secondary Accent (Arc Mode): `#C4BBE8` (Soft Mist Lavender)
  - Status Online / Success: `#5EA884` on `rgba(94, 168, 132, 0.14)` (Soft Sage Green)
  - Status Warning: `#D4A359` on `rgba(212, 163, 89, 0.14)` (Muted Warm Amber)
  - Status Blacklist / Error: `#C96B6B` on `rgba(201, 107, 107, 0.14)` (Soft Dusty Rose)
- **Typography:** `Plus Jakarta Sans` (or `Inter`). Display `28px Bold`, Title `22px SemiBold`, Section `16px SemiBold`, Body `14px Regular`, Micro `12px Medium`.
- **Iconography:** Use modern minimalist **Iconify Phosphor (`ph:`)** icons (`22px–24px`, `1.5px` stroke).
- **UX Laws:** Miller's Law (max 2 bento cards per row), Fitts's Law (`52px` pill buttons, `44px+` tap areas), Hick's Law (max 4 preset message chips `1x–4x`, 2-option `Detik|Menit` toggle).

## Signature Apple iOS Liquid Glass Floating Bottom Navbar (Mode 1 — NOT SOLID DARK)
- Floating capsule (`border-radius: 999px`, height `66px`, bottom margin `20px`) hovering over page content so background charts/cards softly blur through the glass.
- Translucent light-tinted frosted iOS glass: `background: linear-gradient(180deg, rgba(255,255,255,0.22) 0%, rgba(225,232,248,0.10) 100%)`, `backdrop-filter: blur(24px) saturate(180%)`, crisp `1px` specular glass rim `rgba(255,255,255,0.28)`, soft ambient shadow.
- 5 Phosphor icons inside: Active tab inside a crisp `#F4F6FA` white circle with dark `#14161A` icon (`ph:house-fill`); Center primary button inside a `#5878D8` Muted iOS Sapphire circle (`ph:paper-plane-tilt-fill`); other inactive icons in translucent soft white `rgba(241,243,246,0.78)`.

## Mandatory Export Output
Output clean semantic HTML/CSS using exact hex/rgba values above AND a concise Design Token summary (colors, typography, border-radius, spacing, backdrop-filter, Iconify `ph:` IDs) so Antigravity can port it 1:1 into Flutter.
```

---

## BAGIAN B — SPESIFIKASI 6 LAYAR (PILIH SATU PER SATU ATAU GABUNGKAN)

### Screen 1 — Welcome Onboarding & Login (Attach: Foto 1 + `welcome_bg.png`)
```markdown
Design **Screen 1A (Welcome)** and **Screen 1B (Login)** in Soft Matte Dark Mode:
- **Screen 1A (Welcome — matching Photo 1 layout):** Upper 58% displays the attached futuristic dark obsidian & liquid glass 3D abstract artwork seamlessly blurring/fading into `#0D0F12` at the bottom. Lower panel has centered bold title "Welcome to erdifive", calm 2-line subtitle ("Kirim pesan salam WhatsApp otomatis dengan sistem koneksi stabil & terkelola."), and one full-width soft pill button ("Next", `#1F2229` with subtle glass border or `#F1F3F6` soft white pill with dark text).
- **Screen 1B (Login — shown after clicking Next):** Minimalist `#0D0F12` screen with small `erdifive` emblem, title "Masuk Akun", subtitle "Gunakan username & password dari Bot Telegram", two `#1F2229` rounded inputs (`Username`, `Password` with `ph:eye`), small note badge ("1 Akun Terkunci untuk 1 Perangkat"), and full-width `#5878D8` pill CTA ("Login").
```

### Screen 2 — Home Utama + Carousel Card + iOS Liquid Glass Navbar (Attach: Foto 2 + `carousel_card_1.png`)
```markdown
Design **Screen 2 (Home Dashboard — matching Photo 2 layout)**:
- Top Bar: Left greeting "Halo, @antoo" (`#F1F3F6`), right side has 2 subtle circular icon buttons: Navbar Mode Switcher (`ph:sliders-horizontal`) and Notification Bell (`ph:bell`).
- **Hero Carousel Card (replacing the dollar balance area of Photo 2):** Sleek rounded horizontal card (`radius 22px`, height `156px`) featuring the attached futuristic 3D liquid glass prism banner with subtle dark gradient overlay, minimalist glass pill badge "erdifive Active", short tagline "Sistem Pengiriman Stabil", and 3 tiny soft pagination dots underneath.
- **3 Horizontal Pill Action Buttons** (matching Send/Deposit/Scan row): `Kirim` (`ph:paper-plane-tilt`), `Add Sender` (`ph:plus`), `Riwayat` (`ph:clock-counter-clockwise`) in `#1F2229` pill containers with labels underneath.
- **2-Column Bento Cards** (matching Accounts row): Left `#16181D` card with soft amber circular icon (`ph:device-mobile`) showing "2 Aktif" / "Sender Terhubung"; Right `#16181D` card with soft sapphire circular icon (`ph:hourglass-medium`) showing "6 Hari" / "Sisa Masa Aktif".
- **Activity Section at Bottom:** Header "Aktivitas" with `7d | 15d | 30d` filter pills, total "48 Pesan", soft sage green badge "+12% minggu ini", and minimalist vertical rounded bar chart partially visible behind the **Apple iOS Liquid Glass Floating Bottom Navbar**.
```

### Screen 3 — Dashboard Owner (Attach: Foto 3)
```markdown
Design **Screen 3 (Owner Control Dashboard — matching Photo 3 layout exactly)** in `#0D0F12` Soft Matte Dark Mode:
- Top Bar: Circular Owner avatar on left, rounded `#16181D` Search Bar ("Cari username pembeli..."), and 2 subtle icons on right (`ph:qr-code`, `ph:bell`).
- **Large Metallic Dark Hero Card** (`#16181D` with subtle diagonal sheen & hairline border): Top-left label "Owner Panel", username "Admin Owner", top-right `+` button (`ph:plus`), large KPI "124 User Aktif", bottom-left "4 Sender Global Online", bottom-right soft badge "OWNER".
- **2-Column Bento Row:**
  - Left Card ("Aktivitas Pembeli", subtitle "Minggu ini"): Horizontal segmented pill bar in harmonious desaturated tones (`#5878D8`, `#C4BBE8`, `#5EA884`, `#D4A359`).
  - Right Card ("User Blacklist"): Clean overlapping circular status chips showing "3 Terblokir" with soft dusty rose accent `#C96B6B`.
- **Quick Controls & Sender Row:** Left column has 2 stacked dark square icon buttons (`ph:qr-code` & `ph:plus`); Right side has 2 square cards: "Sender Only Owner" (`ph:lock-key`) and "Sender Global" (`ph:globe-hemisphere-west`).
- **Bottom Wide Banner Card:** Title "Pop-up Information", subtitle "Kirim pengumuman error atau info penting ke seluruh pembeli", and subtle pill CTA "Buat Pop-up" with minimalist dark glass orb accent on the right.
- Floating Apple iOS Liquid Glass Bottom Navbar at bottom.
```

### Screen 4 — Pengaturan Pengiriman Pesan + Popup Success (Attach: Foto 4)
```markdown
Design **Screen 4 (Message Composer & Settings — matching Photo 4 stacked dark cards layout)** + **Success Popup Modal variant**:
- Top Bar: Centered title "Kirim Pesan" and subtle pill button "Riwayat" on top-right.
- **Card 1 (3-Column Summary Bar):** `4 Maks` (Batas Pesan) | `10 dtk` (Durasi) | `Global` (Mode Sender).
- **Card 2 (Jumlah Pesan — matching Accent Color circles row):** Label "Jumlah Pengiriman (Maks. 4)" with 4 spacious pill/circle selectors (`1x`, `2x`, `3x`, `4x`); active item highlighted in `#5878D8` with crisp soft white ring.
- **Card 3 (Pilih Sumber Sender — matching 3-box Theme selector):** Label "Sumber Sender" with 3 equal rounded boxes side-by-side: `Pribadi` (`ph:device-mobile`), `Global` (`ph:globe` — active `#5878D8` fill), `Owner Only` (`ph:shield-check`), plus a clean dropdown row below showing selected sender number & `#5EA884` connected dot.
- **Card 4 (Toggle Row):** `ph:sparkle` "Gunakan Template Salam Cepat" with sleek `#5878D8` toggle switch.
- **Card 5 (Detail Pengiriman — matching Daily Goal & Work Start/End card):**
  - Input row: "Nomor Target" (`628xxxxxxxxxx` pill input).
  - Stepper row: "Atur Jumlah Pesan" with compact `- | +` pill stepper on left and `2 pesan` in `#5878D8` on right.
  - Row: "Durasi Jeda" with right pill input (`10` + segmented `Detik | Menit`).
  - Row: "Model Pesan Ucapan" with preview text ("Assalamualaikum, halo kak...") & edit pill.
- Bottom Full-Width `#5878D8` Pill CTA: "Kirim Pesan Salam".
- **Success Popup Overlay Variant:** Centered `#16181D` card (`radius 26px`, hairline glass border) over blurred dark backdrop, featuring `ph:check-circle-fill` (`#5EA884`) inside soft green circle, bold "Success", subtitle "Pesan salam berhasil dijadwalkan untuk dikirim", and full-width `#5878D8` pill button ("Selesai").
```

### Screen 5 — Statistik & Monitoring Owner (Attach: Foto 5 — Converted to Soft Matte Dark)
```markdown
Design **Screen 5 (Owner Analytics & Monitoring — matching Photo 5 layout, strictly converted to `#0D0F12` Soft Matte Dark Mode)**:
- Top Bar: Back circle button (`#1F2229`), centered date/label "Statistik Owner", right icon to create Pop-up Information (`ph:megaphone`).
- Filter Tabs: "Overview" (active `#F1F3F6`) | "Aktivitas Pembeli" (`#636A75`).
- **Top Summary Card (`#16181D`, radius `22px`):** Left side shows "Status Sistem", large "3/124 Blacklist", brief subtitle, and compact pill button "Kelola Blacklist"; Right side shows **2 stacked minimalist circular progress rings** (`88%` Sender Global Online in `#5EA884`, `96%` Sukses Kirim in `#5878D8`).
- **Center Large Semi-Circular Arc Gauge:** Thick smooth rounded arc showing `"94%"` / `"Pengiriman Sukses"` in `#F1F3F6` with `#5878D8` progress fill on `#1F2229` track.
- **Spline Line Chart Card (`#16181D`, radius `22px`):** Header "Aktivitas Pembeli" + date range pill, smooth curved line chart (`#C4BBE8` / `#5878D8`) with a floating pill tooltip (`+15%`) and weekday labels (`Sen`–`Min`).
- **Compact Buyer Activity Log Below:** 2–3 rows showing `@username`, `3x pesan · jeda 15 detik`, and soft status badge.
```

### Screen 6 — Curved Radial Arc Navbar (Mode 2) & Dual-Navbar Preview Switcher (Attach: Foto 6 + Foto 2)
```markdown
Design **Screen 6A (Mode 2 Curved Radial Arc Navbar — matching Photo 6 layout)** and **Screen 6B (Navbar Mode Preview Switcher Bottom Sheet)**:
- **Screen 6A (Curved Radial Arc Overlay):** Full `#0D0F12` frosted dark screen with subtle radial mist glow. Top-left bold title "Navigasi" and 2-line subtitle ("Pilih halaman cepat dengan gestur lengkung"). On the right side, a crisp thin curved arc line runs vertically; 5 menu items follow the curve (`Home`, `Kirim Pesan` [Active], `Kelola Sender`, `Owner Panel`, `Pengaturan`). The active center item (`Kirim Pesan`) stands out with a **Soft Mist Lavender (`#C4BBE8`) rounded pill icon container**, dark icon, bold white label, and a matching `#C4BBE8` tick indicator right on the arc line. Bottom full-width `#C4BBE8` pill button with dark text ("Tutup Menu").
- **Screen 6B (Dual-Navbar Preview Switcher Modal):** Dark rounded bottom sheet (`#16181D`, radius `28px`) titled "Pilih Gaya Navigasi" displaying 2 side-by-side interactive preview cards:
  1. **"Liquid Glass (iOS)"** — mini preview of the frosted translucent bottom capsule navbar (selected with `#5878D8` border).
  2. **"Curved Radial Arc"** — mini preview of the curved right-side arc menu with `#C4BBE8` accent.
  Bottom pill CTA "Terapkan Gaya".
```
