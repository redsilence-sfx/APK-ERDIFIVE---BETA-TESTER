import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../providers/core_providers.dart';
import '../theme/app_colors.dart';
import 'announcement_popup.dart';
import 'curved_arc_navbar.dart';
import 'expanding_pill_navbar.dart';
import 'home_liquid_glass_navbar.dart';
import 'nav_items.dart';

class AppShellScaffold extends ConsumerStatefulWidget {
  final Widget child;
  final String currentLocation;

  const AppShellScaffold({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  @override
  ConsumerState<AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends ConsumerState<AppShellScaffold> {
  bool _arcOpen = false;
  bool _popupOpen = false;

  int _resolveIndex(List<NavDestination> items, String location) {
    if (location.startsWith('/owner')) {
      final idx = items.indexWhere((e) => e.route == '/owner');
      if (idx != -1) return idx;
    }
    for (var i = 0; i < items.length; i++) {
      if (location.startsWith(items[i].route)) return i;
    }
    return 0;
  }

  void _maybeShowAnnouncement(AnnouncementModel? ann) {
    if (ann == null || !ann.isActive || _popupOpen) return;
    final dismissedId = ref.read(dismissedAnnouncementIdProvider);
    if (dismissedId == ann.id) return;

    _popupOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AnnouncementPopup(
          announcement: ann,
          onDismiss: () {
            ref.read(dismissedAnnouncementIdProvider.notifier).state = ann.id;
            Navigator.of(ctx).pop();
          },
        ),
      );
      _popupOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isOwner = user?.isOwner ?? false;
    final mode = ref.watch(navbarModeProvider);
    final items = buildNavDestinations(isOwner: isOwner);
    final currentIndex = _resolveIndex(items, widget.currentLocation);

    ref.listen<AnnouncementModel?>(activeAnnouncementProvider, (_, next) {
      _maybeShowAnnouncement(next);
    });
    final currentAnn = ref.watch(activeAnnouncementProvider);
    _maybeShowAnnouncement(currentAnn);

    void onNavigate(int index) {
      final target = items[index].route;
      if (_arcOpen) setState(() => _arcOpen = false);
      if (target != widget.currentLocation) {
        context.go(target);
      }
    }

    final isHome = widget.currentLocation == '/home';

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: widget.child,
            ),
          ),
          if (mode == NavbarMode.expandingPill)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: isHome
                  ? HomeLiquidGlassNavbar(
                      items: items,
                      currentIndex: currentIndex,
                      onTap: onNavigate,
                    )
                  : ExpandingPillNavbar(
                      items: items,
                      currentIndex: currentIndex,
                      onTap: onNavigate,
                    ),
            )
          else if (!_arcOpen)
            Positioned(
              right: 0,
              bottom: 0,
              child: CurvedArcTriggerButton(
                onPressed: () => setState(() => _arcOpen = true),
              ),
            ),
          if (mode == NavbarMode.curvedArc && _arcOpen)
            Positioned.fill(
              child: CurvedArcOverlay(
                items: items,
                currentIndex: currentIndex,
                roleLabel: isOwner ? 'Owner' : 'Pembeli',
                onSelect: onNavigate,
                onClose: () => setState(() => _arcOpen = false),
              ),
            ),
        ],
      ),
    );
  }
}
