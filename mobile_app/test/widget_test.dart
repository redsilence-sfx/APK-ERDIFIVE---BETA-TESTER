import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:erdifive/core/theme/app_theme.dart';
import 'package:erdifive/core/widgets/curved_arc_navbar.dart';
import 'package:erdifive/core/widgets/expanding_pill_navbar.dart';
import 'package:erdifive/core/widgets/home_liquid_glass_navbar.dart';
import 'package:erdifive/core/widgets/nav_items.dart';
import 'package:erdifive/core/widgets/navbar_switcher_sheet.dart';
import 'package:erdifive/features/auth/data/auth_models.dart';
import 'package:erdifive/features/auth/presentation/login_screen.dart';
import 'package:erdifive/features/composer/data/composer_provider.dart';
import 'package:erdifive/features/composer/presentation/message_composer_screen.dart';
import 'package:erdifive/features/home/data/home_provider.dart';
import 'package:erdifive/features/home/presentation/home_screen.dart';
import 'package:erdifive/features/onboarding/presentation/welcome_screen.dart';
import 'package:erdifive/features/owner_dashboard/data/owner_provider.dart';
import 'package:erdifive/features/owner_dashboard/presentation/owner_dashboard_screen.dart';
import 'package:erdifive/features/owner_stats/presentation/owner_stats_screen.dart';
import 'package:erdifive/features/sender/data/sender_provider.dart';

const _mockUser = UserProfile(
  id: 'u1',
  username: 'owner',
  role: 'owner',
  packageType: 'lifetime',
  accountStatus: 'active',
  tokenVersion: 1,
);

void main() {
  testWidgets('WelcomeScreen renders cleanly on 360x740 without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const WelcomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to erdifive'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LoginScreen validates empty fields cleanly', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.dark, home: const LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Username wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen renders live data without overflow on 360x740',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const mockHome = HomeDashboardData(
      user: _mockUser,
      sendersTotal: 2,
      sendersActive: 1,
      range: '7d',
      chart: [
        DailyPoint(date: '2026-12-10', count: 2),
        DailyPoint(date: '2026-12-11', count: 4),
        DailyPoint(date: '2026-12-12', count: 1),
      ],
      recentJobs: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeDashboardProvider.overrideWith((ref) async => mockHome),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: const HomeScreen(),
            bottomNavigationBar: HomeLiquidGlassNavbar(
              items: buildNavDestinations(isOwner: true),
              currentIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Koneksi Stabil'), findsOneWidget);
    expect(find.text('Add Sender'), findsOneWidget);
    expect(find.text('1 Aktif'), findsOneWidget);
    expect(find.text('Sender Terhubung'), findsOneWidget);
    expect(find.text('7 Pesan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MessageComposerScreen enforces 1..4 count and renders cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sendersProvider.overrideWith((ref) async => const [
                WaSender(
                  id: 's1',
                  scope: 'global',
                  sessionId: 'global_1',
                  label: 'Global 1',
                  phoneNumber: '6281234567890',
                  status: 'connected',
                ),
              ]),
          greetingPresetsProvider.overrideWith((ref) async => const [
                GreetingPreset(
                  id: 'salam_hangat',
                  label: 'Salam Hangat',
                  text: 'Assalamualaikum, halo kak!',
                ),
              ]),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: MessageComposerScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kirim Pesan'), findsOneWidget);
    await tester.tap(find.text('4x'));
    await tester.pumpAndSettle();
    expect(find.text('4 pesan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OwnerDashboardScreen renders cleanly on 360x740 without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const mockOverview = OwnerOverview(
      totalBuyers: 10,
      activeBuyers: 8,
      expiredBuyers: 1,
      blacklistedBuyers: 1,
      ownerOnlyTotal: 1,
      ownerOnlyConnected: 1,
      globalTotal: 2,
      globalConnected: 2,
      totalOnlineSenders: 3,
      todayMessagesSent: 12,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ownerOverviewProvider.overrideWith((ref) async => mockOverview),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: OwnerDashboardScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Owner Panel'), findsOneWidget);
    expect(find.text('8 User Aktif'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OwnerStatsScreen renders cleanly on 360x740 without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const mockStats = OwnerStatsData(
      totalBuyers: 10,
      activeBuyers: 8,
      blacklistedBuyers: 1,
      successRate: 95,
      activeBuyerRatio: 80,
      globalSenderRatio: 100,
      totalMessagesSent: 25,
      dailySeries: [
        {'date': '2026-12-10', 'count': 4},
        {'date': '2026-12-11', 'count': 9},
        {'date': '2026-12-12', 'count': 12},
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ownerStatsProvider.overrideWith((ref) async => mockStats),
          ownerActivitiesProvider.overrideWith((ref) async => const [
                {
                  'username': 'buyer1',
                  'repeat_count': 3,
                  'delay_value': 10,
                  'delay_unit': 'seconds',
                },
              ]),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: OwnerStatsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Statistik Owner'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dual Navbar Mode 1, Mode 2 Arc Overlay, and Switcher Sheet work',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var tapped = -1;
    final items = buildNavDestinations(isOwner: true);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showNavbarSwitcherSheet(ctx),
                  child: const Text('Open Switcher'),
                ),
              ),
            ),
            bottomNavigationBar: ExpandingPillNavbar(
              items: items,
              currentIndex: 0,
              onTap: (i) => tapped = i,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Owner'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Owner'));
    expect(tapped, 3);

    await tester.tap(find.text('Open Switcher'));
    await tester.pumpAndSettle();
    expect(find.text('Expanding Pill'), findsOneWidget);
    expect(find.text('Curved Arc'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: CurvedArcOverlay(
                  items: items,
                  currentIndex: 1,
                  roleLabel: 'Owner',
                  onSelect: (i) => tapped = i,
                  onClose: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Navigasi'), findsOneWidget);
    expect(find.text('Buka Kirim'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
