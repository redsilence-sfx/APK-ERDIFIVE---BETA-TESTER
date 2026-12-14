import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/composer/presentation/history_screen.dart';
import '../../features/composer/presentation/message_composer_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/owner_dashboard/presentation/owner_dashboard_screen.dart';
import '../../features/owner_stats/presentation/owner_stats_screen.dart';
import '../../features/sender/presentation/sender_screen.dart';
import '../widgets/app_shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AuthState>(ref.read(authProvider));
  ref.listen<AuthState>(authProvider, (_, next) {
    authNotifier.value = next;
  });
  ref.onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (!auth.initialized) return null;

      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/welcome' || loc == '/login';

      if (!auth.isAuthenticated) {
        return isAuthRoute ? null : '/login';
      }

      if (isAuthRoute) {
        return '/home';
      }

      if (loc.startsWith('/owner') && !(auth.user?.isOwner ?? false)) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShellScaffold(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, __) => const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/composer',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: MessageComposerScreen()),
          ),
          GoRoute(
            path: '/senders',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SenderScreen()),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: HistoryScreen()),
          ),
          GoRoute(
            path: '/owner',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: OwnerDashboardScreen()),
          ),
          GoRoute(
            path: '/owner/stats',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: OwnerStatsScreen()),
          ),
          GoRoute(
            path: '/account',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: AccountScreen()),
          ),
        ],
      ),
    ],
  );
});
