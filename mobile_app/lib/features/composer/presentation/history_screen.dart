import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/composer_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(messageHistoryProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceCard,
        onRefresh: () async {
          ref.invalidate(messageHistoryProvider);
          await ref.read(messageHistoryProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Pengiriman', style: AppTypography.titleLg),
                IconButton(
                  tooltip: 'Muat ulang',
                  onPressed: () => ref.invalidate(messageHistoryProvider),
                  icon: const Icon(
                    SolarIconsOutline.refresh,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            historyAsync.when(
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
              data: (jobs) {
                if (jobs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          SolarIconsOutline.history,
                          size: 30,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text('Belum ada riwayat pesan', style: AppTypography.headlineSm),
                        const SizedBox(height: 6),
                        Text(
                          'Kirim pesan salam pertama Anda dari halaman Kirim.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm,
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => context.go('/composer'),
                            child: const Text('Buka Kirim Pesan'),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: jobs.map((job) {
                    final ok = job.status == 'completed';
                    final failed = job.status == 'failed';
                    final badgeColor = ok
                        ? AppColors.statusSuccess
                        : failed
                            ? AppColors.statusDanger
                            : AppColors.statusWarning;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '+${job.targetNumber}',
                                style: AppTypography.titleMd.copyWith(
                                  fontFeatures: AppTypography.tabularNums,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: badgeColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    job.status,
                                    style: AppTypography.bodyXs.copyWith(
                                      color: badgeColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            job.greetingText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${job.sentCount}/${job.repeatCount} pesan · Jeda ${job.delayLabel} · ${job.senderScope}',
                            style: AppTypography.bodyXs,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
