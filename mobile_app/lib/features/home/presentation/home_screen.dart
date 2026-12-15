import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/announcement_popup.dart';
import '../../../core/widgets/navbar_switcher_sheet.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../sender/presentation/add_sender_pairing_sheet.dart';
import '../data/home_provider.dart';
import 'frosted_glass_box.dart';
import 'home_featured_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedChip = 'owner';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authProvider).user;
    final homeAsync = ref.watch(homeDashboardProvider);
    final activeAnn = ref.watch(activeAnnouncementProvider);

    final username =
        homeAsync.valueOrNull?.user.username ?? authUser?.username ?? 'user';
    final isOwner =
        homeAsync.valueOrNull?.user.isOwner ?? authUser?.isOwner ?? false;

    return ColoredBox(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Exact Figma background (node 803:1262, opacity 0.90)
          Opacity(
            opacity: 0.90,
            child: Image.asset(
              'assets/home_v2/bg_home_v2.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: Colors.black,
              backgroundColor: const Color(0xEEFFFFFF),
              onRefresh: () async {
                ref.invalidate(homeDashboardProvider);
                await ref.read(homeDashboardProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                children: [
                  // 1. Header - Top Bar (node 803:1339: Left 91x40 Glass Pill | Right 40x40 Gear Circle)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FrostedGlassBox(
                        width: 91,
                        height: 40,
                        borderRadius: 999,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 14,
                              top: 9,
                              child: Semantics(
                                button: true,
                                label: 'Ganti gaya navigasi',
                                child: InkWell(
                                  onTap: () => showNavbarSwitcherSheet(context),
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Center(
                                      child: SvgPicture.asset(
                                        'assets/home_v2/top_app_window_cursor_dark.svg',
                                        width: 20.17,
                                        height: 18.52,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 55,
                              top: 8.5,
                              child: Semantics(
                                button: true,
                                label: 'Notifikasi Pengumuman',
                                child: InkWell(
                                  onTap: () {
                                    if (activeAnn != null &&
                                        activeAnn.isActive) {
                                      showDialog<void>(
                                        context: context,
                                        builder: (ctx) => AnnouncementPopup(
                                          announcement: activeAnn,
                                          onDismiss: () =>
                                              Navigator.of(ctx).pop(),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Belum ada pengumuman aktif saat ini.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      SvgPicture.asset(
                                        'assets/home_v2/top_notif_lines_dark.svg',
                                        width: 22.41,
                                        height: 22.41,
                                      ),
                                      if (activeAnn != null &&
                                          activeAnn.isActive)
                                        Positioned(
                                          right: -1,
                                          top: -1,
                                          child: Container(
                                            width: 6,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              color: AppColors.statusSuccess,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Pengaturan Akun',
                        child: InkWell(
                          onTap: () => context.go('/account'),
                          borderRadius: BorderRadius.circular(999),
                          child: FrostedGlassBox(
                            width: 40,
                            height: 40,
                            borderRadius: 999,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/home_v2/top_setting_dark.svg',
                                width: 20.17,
                                height: 19.46,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // 2. Greeting Display (node 803:1382: "Welcome, @username" / "To Erdifive.")
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Welcome, ',
                              style: AppTypography.headlineLg.copyWith(
                                fontSize: 32,
                                height: 31 / 32,
                                letterSpacing: -0.4,
                                fontWeight: FontWeight.w300,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: '@$username',
                              style: AppTypography.headlineLg.copyWith(
                                fontSize: 32,
                                height: 31 / 32,
                                letterSpacing: -0.4,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'To Erdifive.',
                        style: AppTypography.headlineLg.copyWith(
                          fontSize: 32,
                          height: 31 / 32,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w300,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // 3. Search Bar (node 832:2433: height 46, #EFEFEFCC, radius 100)
                  Container(
                    height: 46,
                    padding: const EdgeInsets.only(left: 16, right: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xCCEFEFEF),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/home_v2/search_icon.svg',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => context.go('/senders'),
                            style: AppTypography.bodyMd.copyWith(
                              color: Colors.black,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari sender atau paket...',
                              hintStyle: AppTypography.bodyMd.copyWith(
                                color: const Color(0xFF6B7B85),
                              ),
                              filled: false,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: 'Riwayat Pengiriman',
                          child: InkWell(
                            onTap: () => context.go('/history'),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/home_v2/search_list_todo.svg',
                                  width: 15.6,
                                  height: 11.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 4. Shortcut Pills Row (node 832:2432: Owner | Pribadi | Global)
                  Row(
                    children: [
                      Expanded(
                        child: _ShortcutChip(
                          label: 'Owner',
                          svgAsset: 'assets/home_v2/chip_add_outline.svg',
                          iconW: 20,
                          iconH: 20,
                          active: _selectedChip == 'owner',
                          onTap: () => setState(() => _selectedChip = 'owner'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShortcutChip(
                          label: 'Pribadi',
                          svgAsset: 'assets/home_v2/chip_save_minus.svg',
                          iconW: 14.06,
                          iconH: 14.06,
                          active: _selectedChip == 'pribadi',
                          onTap: () =>
                              setState(() => _selectedChip = 'pribadi'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShortcutChip(
                          label: 'Global',
                          svgAsset: 'assets/home_v2/chip_monitor.svg',
                          iconW: 20,
                          iconH: 20,
                          active: _selectedChip == 'global',
                          onTap: () => setState(() => _selectedChip = 'global'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 5. Featured Card + 2x2 Scrollable Glass Summary Cards
                  homeAsync.when(
                    loading: () => const FrostedGlassBox(
                      height: 220,
                      borderRadius: 28,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Memuat ringkasan akun...',
                              style: TextStyle(color: Colors.black),
                            ),
                          ],
                        ),
                      ),
                    ),
                    error: (err, _) => FrostedGlassBox(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gagal memuat beranda',
                            style: AppTypography.headlineSm.copyWith(
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            extractApiError(err),
                            style: AppTypography.bodySm.copyWith(
                              color: const Color(0xFF24292D),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () =>
                                  ref.invalidate(homeDashboardProvider),
                              child: const Text('Coba Lagi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    data: (data) => Column(
                      children: [
                        HomeFeaturedCard(
                          selectedCategory: _selectedChip,
                          sendersActive: data.sendersActive,
                          sendersTotal: data.sendersTotal,
                          remainingLabel: data.user.remainingLabel,
                          onUseSender: () => context.go('/composer'),
                          onExplore: () {
                            if (_selectedChip == 'owner' && isOwner) {
                              context.go('/owner');
                            } else if (_selectedChip == 'pribadi') {
                              showAddSenderPairingSheet(
                                context,
                                isOwner: isOwner,
                              );
                            } else {
                              context.go('/senders');
                            }
                          },
                        ),

                        const SizedBox(height: 20),

                        // Row 1 Bento Cards (Harian | Mingguan, node 803:1284)
                        Row(
                          children: [
                            Expanded(
                              child: _GlassPlanCard(
                                svgAsset: 'assets/home_v2/card_kirim_ring.svg',
                                iconW: 25,
                                iconH: 25,
                                title: 'Harian',
                                subtitle:
                                    '${data.sendersActive} Sender Terhubung',
                                onTap: () => context.go('/senders'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _GlassPlanCard(
                                svgAsset:
                                    'assets/home_v2/card_calendar_code.svg',
                                iconW: 17.12,
                                iconH: 17.39,
                                title: 'Mingguan',
                                subtitle:
                                    'Sisa: ${data.user.remainingLabel}',
                                onTap: () => context.go('/account'),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Row 2 Bento Cards (Bulanan | Tahunan, node 803:1310)
                        Row(
                          children: [
                            Expanded(
                              child: _GlassPlanCard(
                                svgAsset:
                                    'assets/home_v2/card_square_cursor.svg',
                                iconW: 22.15,
                                iconH: 22.35,
                                title: 'Bulanan',
                                subtitle:
                                    '${data.totalMessagesInRange} Pesan (${data.range})',
                                onTap: () => context.go('/history'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _GlassPlanCard(
                                svgAsset: 'assets/home_v2/card_copy.svg',
                                iconW: 22.90,
                                iconH: 22.96,
                                title: 'Tahunan',
                                subtitle: isOwner
                                    ? 'Kelola Owner Panel'
                                    : 'Status Akun Aktif',
                                onTap: () => context.go(
                                  isOwner ? '/owner' : '/account',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final String label;
  final String svgAsset;
  final double iconW;
  final double iconH;
  final bool active;
  final VoidCallback onTap;

  const _ShortcutChip({
    required this.label,
    required this.svgAsset,
    required this.iconW,
    required this.iconH,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 37,
        padding: const EdgeInsets.only(left: 4, right: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xCC000000) : const Color(0x61FFFFFF),
          borderRadius: BorderRadius.circular(100),
          border: active
              ? null
              : Border.all(color: const Color(0x36FFFFFF), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 29,
              height: 29,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  svgAsset,
                  width: iconW,
                  height: iconH,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMd.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                  color: active ? Colors.white : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPlanCard extends StatelessWidget {
  final String svgAsset;
  final double iconW;
  final double iconH;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GlassPlanCard({
    required this.svgAsset,
    required this.iconW,
    required this.iconH,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: FrostedGlassBox(
        height: 139,
        borderRadius: 20,
        showBorder: false,
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x8026282E),
              ),
              child: Center(
                child: SvgPicture.asset(
                  svgAsset,
                  width: iconW,
                  height: iconH,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLg.copyWith(
                    fontSize: 20,
                    height: 26 / 20,
                    letterSpacing: -0.3,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    fontSize: 12,
                    height: 18 / 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF24292D),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
