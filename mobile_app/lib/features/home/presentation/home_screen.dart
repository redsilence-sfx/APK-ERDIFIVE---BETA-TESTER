import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'figma_home_icons.dart';
import 'frosted_glass_box.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _carouselCtrl = PageController();
  int _slideIndex = 0;

  @override
  void dispose() {
    _carouselCtrl.dispose();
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
    final sendersActive = homeAsync.valueOrNull?.sendersActive ?? 0;
    final statusHeadline =
        sendersActive > 0 ? 'Koneksi Stabil' : 'Menunggu Sender';

    return Stack(
      fit: StackFit.expand,
      children: [
        // Exact full-bleed background from ui_home_baru/background/bg_home.jpeg
        Image.asset(
          'assets/images/bg_home.jpeg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.onPrimary,
            backgroundColor: const Color(0xEEFFFFFF),
            onRefresh: () async {
              ref.invalidate(homeDashboardProvider);
              await ref.read(homeDashboardProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 116),
              children: [
                // 1. Top Header Bar (1:1 Figma: Sliders | Frosted 2-icon Pill | Frosted Gear Circle)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Ganti gaya navigasi',
                      child: InkWell(
                        onTap: () => showNavbarSwitcherSheet(context),
                        borderRadius: BorderRadius.circular(999),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: FigmaHomeIcon(
                              FigmaHomeIconType.sliders,
                              size: 22,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Center Liquid Glass 2-icon pill
                    FrostedGlassBox(
                      height: 44,
                      borderRadius: 999,
                      blurSigma: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x3CD9D9D9),
                          Color(0x14FFFFFF),
                        ],
                      ),
                      borderColor: const Color(0x88FFFFFF),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              if (activeAnn != null && activeAnn.isActive) {
                                showDialog<void>(
                                  context: context,
                                  builder: (ctx) => AnnouncementPopup(
                                    announcement: activeAnn,
                                    onDismiss: () => Navigator.of(ctx).pop(),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Belum ada pengumuman aktif saat ini.',
                                    ),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const FigmaHomeIcon(
                                    FigmaHomeIconType.chatPointer,
                                    size: 21,
                                    color: AppColors.textWhite,
                                  ),
                                  if (activeAnn != null && activeAnn.isActive)
                                    Positioned(
                                      right: -2,
                                      top: -2,
                                      child: Container(
                                        width: 7,
                                        height: 7,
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
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => context.go('/history'),
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: FigmaHomeIcon(
                                FigmaHomeIconType.notifCard,
                                size: 20,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Right Liquid Glass circular Settings gear
                    Semantics(
                      button: true,
                      label: 'Pengaturan Akun',
                      child: InkWell(
                        onTap: () => context.go('/account'),
                        borderRadius: BorderRadius.circular(999),
                        child: const FrostedGlassBox(
                          width: 44,
                          height: 44,
                          borderRadius: 999,
                          blurSigma: 20,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x38D9D9D9),
                              Color(0x10FFFFFF),
                            ],
                          ),
                          borderColor: Color(0x88FFFFFF),
                          child: Center(
                            child: FigmaHomeIcon(
                              FigmaHomeIconType.gear,
                              size: 21,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 2. Hero Greeting Block ("Halo, @username" / "Koneksi Stabil")
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Halo, ',
                              style: AppTypography.headlineLg.copyWith(
                                fontSize: 32,
                                height: 1.12,
                                fontWeight: FontWeight.w300,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: '@$username',
                              style: AppTypography.headlineLg.copyWith(
                                fontSize: 32,
                                height: 1.12,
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
                        statusHeadline,
                        style: AppTypography.headlineLg.copyWith(
                          fontSize: 32,
                          height: 1.12,
                          fontWeight: FontWeight.w300,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 3. 5 Circular Neutral Smoked-Glass Quick-Action Buttons (1:1 Figma)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickCircleAction(
                      icon: FigmaHomeIconType.plus,
                      label: 'Add Sender',
                      onTap: () => showAddSenderPairingSheet(
                        context,
                        isOwner: isOwner,
                      ),
                    ),
                    _QuickCircleAction(
                      icon: FigmaHomeIconType.globeStand,
                      label: 'Global 1',
                      onTap: () => context.go('/composer'),
                    ),
                    _QuickCircleAction(
                      icon: FigmaHomeIconType.serverBox,
                      label: 'Global 2',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      icon: FigmaHomeIconType.userOutline,
                      label: 'Pribadi',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      icon: FigmaHomeIconType.crown,
                      label: 'Owner',
                      onTap: () {
                        if (isOwner) {
                          context.go('/owner');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Panel ini khusus akun Owner.'),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 4. Main Content (Carousel Card + 2 Liquid Glass Bento Cards)
                homeAsync.when(
                  loading: () => const FrostedGlassBox(
                    height: 154,
                    borderRadius: 24,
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
                            color: Colors.black.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: AppColors.textWhite,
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
                      // Clean Carousel Card with carousel_card_1.png (NO corner badge box!)
                      SizedBox(
                        height: 154,
                        child: PageView.builder(
                          controller: _carouselCtrl,
                          itemCount: 3,
                          onPageChanged: (i) => setState(() => _slideIndex = i),
                          itemBuilder: (context, index) {
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0x88FFFFFF),
                                  width: 1.05,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(23),
                                child: Image.asset(
                                  'assets/images/carousel_card_1.png',
                                  fit: BoxFit.cover,
                                  alignment: index == 0
                                      ? Alignment.center
                                      : index == 1
                                          ? Alignment.topCenter
                                          : Alignment.bottomCenter,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Minimal centered carousel pagination pill (1:1 Figma)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final active = i == _slideIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 18 : 6,
                            height: 5,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xD9FFFFFF)
                                  : const Color(0x55FFFFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 20),

                      // 5. 2-Column Crystal-Clear Liquid Glass Bento Cards (1:1 Figma)
                      Row(
                        children: [
                          Expanded(
                            child: _GlassStatCard(
                              iconWidget: Image.asset(
                                'assets/icons/nav_ring.png',
                                width: 22,
                                height: 22,
                                color: AppColors.textWhite,
                              ),
                              value: '${data.sendersActive} Aktif',
                              label: 'Sender Terhubung',
                              onTap: () => context.go('/senders'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _GlassStatCard(
                              iconWidget: const FigmaHomeIcon(
                                FigmaHomeIconType.calendarCode,
                                size: 21,
                                color: AppColors.textWhite,
                              ),
                              value: data.user.remainingLabel,
                              label: 'Sisa Masa Aktif',
                              onTap: () => context.go('/account'),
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
    );
  }
}

class _QuickCircleAction extends StatelessWidget {
  final FigmaHomeIconType icon;
  final String label;
  final VoidCallback onTap;

  const _QuickCircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x61000000),
                    ),
                    child: Center(
                      child: FigmaHomeIcon(
                        icon,
                        size: 24,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.bodyXs.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassStatCard extends StatelessWidget {
  final Widget iconWidget;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _GlassStatCard({
    required this.iconWidget,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: FrostedGlassBox(
        height: 162,
        borderRadius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x66000000),
              ),
              child: Center(child: iconWidget),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLg.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    color: Colors.black.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w400,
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
