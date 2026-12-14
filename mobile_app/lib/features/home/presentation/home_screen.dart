import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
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

    final username = homeAsync.valueOrNull?.user.username ??
        authUser?.username ??
        'user';
    final isOwner = homeAsync.valueOrNull?.user.isOwner ??
        authUser?.isOwner ??
        false;
    final sendersActive = homeAsync.valueOrNull?.sendersActive ?? 0;
    final statusHeadline =
        sendersActive > 0 ? 'Koneksi Stabil' : 'Menunggu Sender';

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-bleed ocean wave background provided by user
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 116),
              children: [
                // 1. Top Header Bar (Left sliders, Center frosted pill, Right gear circle)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Ganti gaya navigasi',
                      onPressed: () => showNavbarSwitcherSheet(context),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(
                        SolarIconsOutline.tuning_2,
                        size: 22,
                        color: AppColors.textWhite,
                      ),
                    ),
                    // Center frosted glass 2-icon pill
                    FrostedGlassBox(
                      height: 44,
                      borderRadius: 999,
                      blurSigma: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0x52FFFFFF),
                          Color(0x22FFFFFF),
                        ],
                      ),
                      borderColor: const Color(0x75FFFFFF),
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
                                  const Icon(
                                    SolarIconsOutline.chatSquareArrow,
                                    size: 20,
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
                              child: Icon(
                                SolarIconsBold.widget_2,
                                size: 19,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Right frosted glass circular settings button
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
                          blurSigma: 14,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0x45FFFFFF),
                              Color(0x1CFFFFFF),
                            ],
                          ),
                          borderColor: Color(0x70FFFFFF),
                          child: Center(
                            child: Icon(
                              SolarIconsBold.settings,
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
                                fontSize: 31,
                                height: 1.15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.onPrimary,
                              ),
                            ),
                            TextSpan(
                              text: '@$username',
                              style: AppTypography.headlineLg.copyWith(
                                fontSize: 31,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPrimary,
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
                          fontSize: 31,
                          height: 1.15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 3. Row of 5 Circular Frosted Quick-Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickCircleAction(
                      icon: Icons.add,
                      label: 'Add Sender',
                      onTap: () => showAddSenderPairingSheet(
                        context,
                        isOwner: isOwner,
                      ),
                    ),
                    _QuickCircleAction(
                      icon: SolarIconsOutline.global,
                      label: 'Global 1',
                      onTap: () => context.go('/composer'),
                    ),
                    _QuickCircleAction(
                      icon: SolarIconsOutline.serverSquare,
                      label: 'Global 2',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      icon: SolarIconsOutline.userRounded,
                      label: 'Pribadi',
                      onTap: () => context.go('/senders'),
                    ),
                    _QuickCircleAction(
                      icon: SolarIconsOutline.crown,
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

                // 4. Main Content (Loading / Error / Data)
                homeAsync.when(
                  loading: () => const FrostedGlassBox(
                    height: 152,
                    borderRadius: 24,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Memuat ringkasan akun...',
                            style: TextStyle(color: AppColors.onPrimary),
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
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          extractApiError(err),
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onPrimary.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.onPrimary,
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
                      // Big Frosted Glass Carousel Card (1:1 Figma proportion)
                      SizedBox(
                        height: 148,
                        child: PageView(
                          controller: _carouselCtrl,
                          onPageChanged: (i) => setState(() => _slideIndex = i),
                          children: [
                            // Slide 1: Clean frosted hero status card
                            FrostedGlassBox(
                              borderRadius: 24,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0x5513242E),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: data.sendersActive > 0
                                                      ? AppColors.statusSuccess
                                                      : AppColors.statusDanger,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  data.sendersActive > 0
                                                      ? 'erdifive Active'
                                                      : 'Sender Offline',
                                                  overflow: TextOverflow.ellipsis,
                                                  style: AppTypography.bodyXs
                                                      .copyWith(
                                                    color: AppColors.textWhite,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${data.totalMessagesInRange} Pesan',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.onPrimary,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures:
                                              AppTypography.tabularNums,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Aktivitas ${data.range}',
                                        style: AppTypography.titleMd.copyWith(
                                          color: AppColors.onPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${data.sendersActive} dari ${data.sendersTotal} sender siap kirim',
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.onPrimary
                                              .withValues(alpha: 0.72),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Slide 2: Compact 7-day bar chart inside frosted glass
                            FrostedGlassBox(
                              borderRadius: 24,
                              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                              child: _FrostedMiniChart(
                                points: data.chart,
                                totalMessages: data.totalMessagesInRange,
                              ),
                            ),
                            // Slide 3: Quick Send shortcut
                            InkWell(
                              onTap: () => context.go('/composer'),
                              borderRadius: BorderRadius.circular(24),
                              child: FrostedGlassBox(
                                borderRadius: 24,
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Kirim Pesan Salam',
                                      style: AppTypography.titleLg.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Ketuk untuk menjadwalkan 1x sampai 4x pesan otomatis',
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onPrimary
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Minimal centered carousel indicator pill (matches Figma)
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
                                  ? const Color(0xE0FFFFFF)
                                  : const Color(0x66FFFFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 20),

                      // 5. 2-Column Frosted Glass Bento Cards (exact Figma layout)
                      Row(
                        children: [
                          Expanded(
                            child: _GlassStatCard(
                              iconWidget: Image.asset(
                                'assets/icons/nav_ring.png',
                                width: 20,
                                height: 20,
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
                              iconWidget: const Icon(
                                SolarIconsOutline.calendarDate,
                                size: 20,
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
  final IconData icon;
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
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x8A1D313B),
                      border: Border.all(
                        color: const Color(0x40FFFFFF),
                        width: 1,
                      ),
                    ),
                    child: Icon(icon, size: 22, color: AppColors.textWhite),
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
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600,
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
        height: 158,
        borderRadius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x8A1D313B),
                border: Border.all(color: const Color(0x35FFFFFF)),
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
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w500,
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

class _FrostedMiniChart extends StatelessWidget {
  final List<DailyPoint> points;
  final int totalMessages;

  const _FrostedMiniChart({
    required this.points,
    required this.totalMessages,
  });

  @override
  Widget build(BuildContext context) {
    final visible =
        points.length > 7 ? points.sublist(points.length - 7) : points;
    var maxCount = 0;
    for (final p in visible) {
      if (p.count > maxCount) maxCount = p.count;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Grafik Pengiriman',
              style: AppTypography.labelMd.copyWith(
                color: AppColors.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$totalMessages Pesan',
              style: AppTypography.bodyXs.copyWith(
                color: AppColors.onPrimary,
                fontWeight: FontWeight.w700,
                fontFeatures: AppTypography.tabularNums,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: visible.map((p) {
              final ratio = maxCount == 0 ? 0.18 : (p.count / maxCount);
              final isPeak = maxCount > 0 && p.count == maxCount;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FractionallySizedBox(
                    heightFactor: ratio.clamp(0.18, 1.0),
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isPeak
                            ? AppColors.onPrimary
                            : AppColors.onPrimary.withValues(alpha: 0.30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
