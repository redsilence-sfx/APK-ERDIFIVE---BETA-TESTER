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
        // Exact Figma background (ui_home_baru/background/bg_home.jpeg)
        Image.asset(
          'assets/images/bg_home.jpeg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
              children: [
                // 1. Header - Top Bar (node 770:1132)
                SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Ganti gaya navigasi (node 770:1136)
                      Semantics(
                        button: true,
                        label: 'Ganti gaya navigasi',
                        child: InkWell(
                          onTap: () => showNavbarSwitcherSheet(context),
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/figma/top_sliders.svg',
                                width: 17.92,
                                height: 14.58,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Center: icon_atas (91x40 Liquid Glass pill, node 785:2836)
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
                                label: 'Riwayat Pengiriman',
                                child: InkWell(
                                  onTap: () => context.go('/history'),
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Center(
                                      child: SvgPicture.asset(
                                        'assets/icons/figma/top_app_window_cursor.svg',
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
                                        'assets/icons/figma/top_notif_lines.svg',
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
                      // Right: Settings circle (40x40 Liquid Glass, node 785:2804)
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
                                'assets/icons/figma/top_setting.svg',
                                width: 20.17,
                                height: 19.46,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 34),

                // 2. Section - Status Akun (node 785:2520)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Halo, ',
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
                      statusHeadline,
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

                const SizedBox(height: 34),

                // 3. Section - Daftar Sender Cepat (node 785:2752: 5 circles #26282e80, 48x48)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickCircleAction(
                      svgAsset: 'assets/icons/figma/circle_add_sender.svg',
                      iconWidth: 14.63,
                      iconHeight: 14.63,
                      label: 'Add Sender',
                      onTap: () => showAddSenderPairingSheet(
                        context,
                        isOwner: isOwner,
                      ),
                    ),
                    _QuickCircleAction(
                      svgAsset: 'assets/icons/figma/circle_global1.svg',
                      iconWidth: 17.88,
                      iconHeight: 19.71,
                      label: 'Global 1',
                      onTap: () => context.go('/composer'),
                    ),
                    _QuickCircleAction(
                      svgAsset: 'assets/icons/figma/circle_global2.svg',
                      iconWidth: 18.81,
                      iconHeight: 17.06,
                      label: 'Global 2',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      svgAsset: 'assets/icons/figma/circle_pribadi.svg',
                      iconWidth: 15.31,
                      iconHeight: 18.81,
                      label: 'Pribadi',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      svgAsset: 'assets/icons/figma/circle_owner.svg',
                      iconWidth: 21,
                      iconHeight: 21,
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

                const SizedBox(height: 22),

                // 4. Carousel + 2 Liquid Glass Bento Cards
                homeAsync.when(
                  loading: () => const FrostedGlassBox(
                    height: 139,
                    borderRadius: 20,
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
                    borderRadius: 20,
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
                      // Carousel Card (height 139, radius 20, exact carousel_card_1.png, NO corner badge)
                      Container(
                        height: 139,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 56,
                              offset: Offset(0, 24),
                            ),
                          ],
                        ),
                        child: PageView.builder(
                          controller: _carouselCtrl,
                          itemCount: 3,
                          onPageChanged: (i) => setState(() => _slideIndex = i),
                          itemBuilder: (context, index) {
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(19),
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
                      // Exact Slide pagination (node 785:3017: 16x6 #F5F6F8 + 6x6 #8E929B66)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final active = i == _slideIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFF5F6F8)
                                  : const Color(0x668E929B),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 22),

                      // 5. 2-Column Liquid Glass Bento Cards (node 782:2267: height 139, radius 20, gap 12)
                      Row(
                        children: [
                          Expanded(
                            child: _GlassStatCard(
                              svgAsset: 'assets/icons/figma/card_kirim_ring.svg',
                              iconWidth: 25,
                              iconHeight: 25,
                              value: '${data.sendersActive} Aktif',
                              label: 'Sender Terhubung',
                              onTap: () => context.go('/senders'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlassStatCard(
                              svgAsset:
                                  'assets/icons/figma/card_calendar_code.svg',
                              iconWidth: 17.12,
                              iconHeight: 17.39,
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
  final String svgAsset;
  final double iconWidth;
  final double iconHeight;
  final String label;
  final VoidCallback onTap;

  const _QuickCircleAction({
    required this.svgAsset,
    required this.iconWidth,
    required this.iconHeight,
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
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x8026282E),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: SvgPicture.asset(
                    svgAsset,
                    width: iconWidth,
                    height: iconHeight,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.bodyXs.copyWith(
                  fontSize: 11,
                  height: 14 / 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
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
  final String svgAsset;
  final double iconWidth;
  final double iconHeight;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _GlassStatCard({
    required this.svgAsset,
    required this.iconWidth,
    required this.iconHeight,
    required this.value,
    required this.label,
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
                  width: iconWidth,
                  height: iconHeight,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLg.copyWith(
                    fontSize: 20,
                    height: 26 / 20,
                    letterSpacing: -0.3,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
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
