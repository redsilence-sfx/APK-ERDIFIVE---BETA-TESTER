# BAB 3.4 — Struktur Folder Modular Flutter (`mobile_app/`)

Wajib mengikuti arsitektur **Feature-First** agar kode bersih, ringan dibaca, dan tidak menumpuk di satu file:

```text
mobile_app/
├── pubspec.yaml                  # dio, flutter_riverpod, go_router, flutter_secure_storage,
│                                 # supabase_flutter, phosphor_flutter, google_fonts, fl_chart,
│                                 # qr_flutter, shared_preferences, uuid
├── assets/
│   └── images/
│       ├── welcome_bg.png        # Aset 4K latar Welcome (fade blur bawah)
│       └── carousel_card_1.png   # Aset 4K banner Carousel Card futuristik
└── lib/
    ├── main.dart
    ├── app.dart                  # ProviderScope + MaterialApp.router + Global Announcement Listener
    ├── core/
    │   ├── config/               # env_config.dart (API_BASE_URL, SUPABASE_URL, SUPABASE_ANON_KEY)
    │   ├── theme/                # app_colors.dart, app_typography.dart, app_theme.dart
    │   ├── network/              # dio_client.dart, auth_interceptor.dart
    │   ├── services/             # device_id_service.dart, auth_realtime_service.dart, error_reporter_service.dart
    │   ├── router/               # app_router.dart (auth guard + owner guard)
    │   └── widgets/
    │       ├── liquid_glass_navbar.dart     # Mode 1: Apple iOS Liquid Glass Dock
    │       ├── curved_arc_navbar.dart       # Mode 2: Curved Radial Arc Overlay
    │       ├── navbar_switcher_sheet.dart   # Modal Preview & Pilih 2 Tipe Navbar
    │       ├── app_shell_scaffold.dart      # Wrapper otomatis berganti Mode 1 <-> Mode 2
    │       └── announcement_popup.dart      # Modal Pop-up Information dari Owner
    └── features/
        ├── onboarding/           # welcome_screen.dart (Ref Foto 1)
        ├── auth/                 # login_screen.dart, auth_provider.dart, auth_repository.dart
        ├── home/                 # home_screen.dart (Ref Foto 2), carousel_widget.dart, activity_chart.dart
        ├── sender/               # sender_screen.dart, add_sender_pairing_sheet.dart, sender_provider.dart
        ├── composer/             # message_composer_screen.dart (Ref Foto 4), success_popup.dart
        ├── owner_dashboard/      # owner_dashboard_screen.dart (Ref Foto 3), blacklist_sheet.dart, popup_creator_sheet.dart
        └── owner_stats/          # owner_stats_screen.dart (Ref Foto 5), arc_gauge_widget.dart, spline_chart_widget.dart
```
