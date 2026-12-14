import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../owner_dashboard/data/owner_provider.dart';
import '../../owner_dashboard/presentation/blacklist_sheet.dart';
import '../../owner_dashboard/presentation/popup_creator_sheet.dart';
import 'arc_gauge_widget.dart';
import 'spline_chart_widget.dart';

class OwnerStatsScreen extends ConsumerStatefulWidget {
  const OwnerStatsScreen({super.key});

  @override
  ConsumerState<OwnerStatsScreen> createState() => _OwnerStatsScreenState();
}

class _OwnerStatsScreenState extends ConsumerState<OwnerStatsScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(ownerStatsProvider);
    final activitiesAsync = ref.watch(ownerActivitiesProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceCard,
        onRefresh: () async {
          ref.invalidate(ownerStatsProvider);
          ref.invalidate(ownerActivitiesProvider);
          await ref.read(ownerStatsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
          children: [
            // 1. Top Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Kembali ke Owner Panel',
                  onPressed: () => context.go('/owner'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceCard,
                    minimumSize: const Size(44, 44),
                    side: const BorderSide(color: AppColors.borderHairline),
                  ),
                  icon: const Icon(
                    SolarIconsOutline.altArrowLeft,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Statistik Owner',
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Buat Pop-up Information',
                  onPressed: () => showPopupCreatorSheet(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceCard,
                    minimumSize: const Size(44, 44),
                    side: const BorderSide(color: AppColors.borderHairline),
                  ),
                  icon: const Icon(
                    SolarIconsOutline.speakerMinimalistic,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Clean Tab Row
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _StatsTab(
                  label: 'Overview',
                  active: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _StatsTab(
                  label: 'Aktivitas Pembeli',
                  active: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ],
            ),
            const SizedBox(height: 18),

            if (_tabIndex == 0)
              statsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textPrimary,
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
                  child: Text(extractApiError(err), style: AppTypography.bodySm),
                ),
                data: (stats) => Column(
                  children: [
                    // 3. Top Summary Card + 2 Stacked Progress Rings
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Status Pengguna', style: AppTypography.bodyXs),
                                const SizedBox(height: 4),
                                Text(
                                  '${stats.blacklistedBuyers} / ${stats.totalBuyers} Blacklist',
                                  style: AppTypography.titleLg.copyWith(
                                    fontFeatures: AppTypography.tabularNums,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${stats.activeBuyers} akun pembeli aktif',
                                  style: AppTypography.bodyXs,
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  height: 38,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      textStyle: AppTypography.bodyXs.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    onPressed: () => showBlacklistManagerSheet(
                                      context,
                                      initialFilter: 'blacklisted',
                                    ),
                                    child: const Text('Kelola Blacklist'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              _ThinRing(
                                percent: stats.activeBuyerRatio,
                                tooltip: 'Rasio Pembeli Aktif',
                              ),
                              const SizedBox(height: 12),
                              _ThinRing(
                                percent: stats.globalSenderRatio,
                                tooltip: 'Rasio Sender Global Online',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Center Large Arc Gauge
                    ArcGaugeWidget(
                      percentage: stats.successRate,
                      caption: 'Pengiriman Sukses',
                    ),
                    Text('Monitor Ekosistem', style: AppTypography.titleMd),
                    const SizedBox(height: 20),

                    // 5. Smooth Spline Line Chart Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Aktivitas Pembeli',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.headlineSm,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    SolarIconsOutline.calendar,
                                    size: 15,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${stats.totalMessagesSent} pesan (7h)',
                                    style: AppTypography.bodyXs.copyWith(
                                      fontFeatures: AppTypography.tabularNums,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SplineChartWidget(dailySeries: stats.dailySeries),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 6. Compact Buyer Activity Preview
                    _BuyerActivityList(
                      activitiesAsync: activitiesAsync,
                      limit: 5,
                    ),
                  ],
                ),
              )
            else
              _BuyerActivityList(
                activitiesAsync: activitiesAsync,
                limit: 40,
              ),
          ],
        ),
      ),
    );
  }
}

class _StatsTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _StatsTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: active
              ? AppTypography.headlineSm
              : AppTypography.titleMd.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _ThinRing extends StatelessWidget {
  final int percent;
  final String tooltip;

  const _ThinRing({required this.percent, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0, 100);
    return Tooltip(
      message: '$tooltip: $p%',
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: CircularProgressIndicator(
                value: p / 100,
                strokeWidth: 3.5,
                backgroundColor: AppColors.surfaceBadge,
                valueColor: const AlwaysStoppedAnimation(AppColors.textPrimary),
                strokeCap: StrokeCap.round,
              ),
            ),
            Text(
              '$p%',
              style: AppTypography.bodyXs.copyWith(
                color: AppColors.textPrimary,
                fontFeatures: AppTypography.tabularNums,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuyerActivityList extends StatelessWidget {
  final AsyncValue<List<Map<String, dynamic>>> activitiesAsync;
  final int limit;

  const _BuyerActivityList({
    required this.activitiesAsync,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    return activitiesAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (err, _) => Text(extractApiError(err), style: AppTypography.bodySm),
      data: (list) {
        if (list.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Text(
              'Belum ada aktivitas pengiriman dari pembeli.',
              style: AppTypography.bodySm,
            ),
          );
        }

        final visible = list.take(limit).toList();
        return Column(
          children: visible.map((row) {
            final unit = row['delay_unit'] == 'minutes' ? 'menit' : 'detik';
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.borderHairline),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '@${row['username']}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd,
                    ),
                  ),
                  Text(
                    '${row['repeat_count']}x pesan · ${row['delay_value']} $unit',
                    style: AppTypography.bodyXs.copyWith(
                      fontFeatures: AppTypography.tabularNums,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
