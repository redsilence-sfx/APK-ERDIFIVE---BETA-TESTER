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
import 'activity_chart.dart';
import 'carousel_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authProvider).user;
    final range = ref.watch(homeRangeProvider);
    final homeAsync = ref.watch(homeDashboardProvider);
    final activeAnn = ref.watch(activeAnnouncementProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceCard,
        onRefresh: () async {
          ref.invalidate(homeDashboardProvider);
          await ref.read(homeDashboardProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
          children: [
            // Top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Halo, @${authUser?.username ?? ''}',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Ganti gaya navigasi',
                      onPressed: () => showNavbarSwitcherSheet(context),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(
                        SolarIconsOutline.tuning_2,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Notifikasi pengumuman',
                      onPressed: () {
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
                              content: Text('Belum ada pengumuman aktif saat ini.'),
                            ),
                          );
                        }
                      },
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            SolarIconsOutline.bell,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                          if (activeAnn != null && activeAnn.isActive)
                            Positioned(
                              right: -1,
                              top: -1,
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
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            homeAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(height: 12),
                      Text('Memuat ringkasan akun...'),
                    ],
                  ),
                ),
              ),
              error: (err, _) => Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gagal memuat beranda', style: AppTypography.headlineSm),
                    const SizedBox(height: 6),
                    Text(extractApiError(err), style: AppTypography.bodySm),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => ref.invalidate(homeDashboardProvider),
                        child: const Text('Coba Lagi'),
                      ),
                    ),
                  ],
                ),
              ),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeroCarousel(
                    sendersActive: data.sendersActive,
                    sendersTotal: data.sendersTotal,
                    remainingLabel: data.user.remainingLabel,
                  ),
                  const SizedBox(height: 20),
                  // 3 Horizontal Pill Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionPill(
                          icon: SolarIconsOutline.plain2,
                          label: 'Kirim',
                          onTap: () => context.go('/composer'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionPill(
                          icon: SolarIconsOutline.addCircle,
                          label: 'Add Sender',
                          onTap: () => showAddSenderPairingSheet(
                            context,
                            isOwner: data.user.isOwner,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionPill(
                          icon: SolarIconsOutline.history,
                          label: 'Riwayat',
                          onTap: () => context.go('/history'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Ringkasan Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ringkasan', style: AppTypography.headlineSm),
                      TextButton(
                        onPressed: () => context.go('/senders'),
                        child: Text(
                          'Lihat semua',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: SolarIconsBold.smartphone,
                          value: '${data.sendersActive} Aktif',
                          label: 'Sender Terhubung',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: SolarIconsBold.hourglass,
                          value: data.user.remainingLabel,
                          label: 'Sisa Masa Aktif',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  HomeActivityChart(
                    selectedRange: range,
                    onRangeChanged: (next) {
                      ref.read(homeRangeProvider.notifier).state = next;
                    },
                    points: data.chart,
                    totalMessages: data.totalMessagesInRange,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Container(
            height: 48,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.surfaceBadge,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 20),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleLg.copyWith(
              fontFeatures: AppTypography.tabularNums,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm,
          ),
        ],
      ),
    );
  }
}
