import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/sender_provider.dart';
import 'add_sender_pairing_sheet.dart';

class SenderScreen extends ConsumerWidget {
  const SenderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final isOwner = user?.isOwner ?? false;
    final sendersAsync = ref.watch(sendersProvider);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceCard,
        onRefresh: () async {
          ref.invalidate(sendersProvider);
          await ref.read(sendersProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Daftar Sender', style: AppTypography.titleLg),
                InkWell(
                  onTap: () => showAddSenderPairingSheet(
                    context,
                    isOwner: isOwner,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.textPrimary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          SolarIconsBold.addCircle,
                          size: 16,
                          color: AppColors.onPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tambah',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            sendersAsync.when(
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
                      Text('Memuat daftar sender...'),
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
                    Text('Gagal memuat sender', style: AppTypography.headlineSm),
                    const SizedBox(height: 6),
                    Text(extractApiError(err), style: AppTypography.bodySm),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => ref.invalidate(sendersProvider),
                        child: const Text('Muat Ulang'),
                      ),
                    ),
                  ],
                ),
              ),
              data: (senders) {
                if (senders.isEmpty) {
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
                          SolarIconsOutline.smartphone,
                          size: 32,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text('Belum ada sender aktif', style: AppTypography.headlineSm),
                        const SizedBox(height: 6),
                        Text(
                          'Tambahkan nomor WhatsApp sender lewat Kode Pairing atau QR agar siap mengirim pesan salam.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: () => showAddSenderPairingSheet(
                              context,
                              isOwner: isOwner,
                            ),
                            child: const Text('Tambah Sender Pertama'),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: senders.map((sender) {
                    final canDelete = isOwner ||
                        (sender.scope == 'personal' &&
                            sender.ownerUserId == user?.id);
                    final statusColor = sender.isConnected
                        ? AppColors.statusSuccess
                        : sender.isReconnecting
                            ? AppColors.statusWarning
                            : AppColors.statusDanger;
                    final statusLabel = sender.isConnected
                        ? 'Connected'
                        : sender.isReconnecting
                            ? 'Reconnecting'
                            : sender.status == 'pairing'
                                ? 'Pairing'
                                : 'Offline';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              sender.scope == 'global'
                                  ? SolarIconsOutline.global
                                  : sender.scope == 'owner_only'
                                      ? SolarIconsOutline.lockKeyhole
                                      : SolarIconsOutline.smartphone,
                              size: 20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sender.label,
                                  style: AppTypography.titleMd,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '+${sender.phoneNumber} · ${sender.scopeLabel}',
                                  style: AppTypography.bodySm.copyWith(
                                    fontFeatures: AppTypography.tabularNums,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      statusLabel,
                                      style: AppTypography.bodyXs.copyWith(
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (canDelete)
                            IconButton(
                              tooltip: 'Hapus sender',
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(senderRepositoryProvider)
                                      .deleteSender(sender.id);
                                  ref.invalidate(sendersProvider);
                                } catch (err) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(extractApiError(err)),
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(
                                SolarIconsOutline.trashBinTrash,
                                size: 20,
                                color: AppColors.statusDanger,
                              ),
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
