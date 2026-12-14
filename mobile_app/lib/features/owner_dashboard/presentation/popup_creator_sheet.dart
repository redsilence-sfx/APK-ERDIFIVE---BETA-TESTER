import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/owner_provider.dart';

Future<void> showPopupCreatorSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (_) => const _PopupCreatorSheet(),
  );
}

class _PopupCreatorSheet extends ConsumerStatefulWidget {
  const _PopupCreatorSheet();

  @override
  ConsumerState<_PopupCreatorSheet> createState() => _PopupCreatorSheetState();
}

class _PopupCreatorSheetState extends ConsumerState<_PopupCreatorSheet> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _severity = 'info';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Judul dan isi pengumuman wajib diisi.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(ownerRepositoryProvider).createAnnouncement(
            title: _titleCtrl.text.trim(),
            body: _bodyCtrl.text.trim(),
            severity: _severity,
            isActive: true,
          );
      ref.invalidate(ownerOverviewProvider);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pop-up Information berhasil dikirim ke semua pembeli.'),
          ),
        );
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = extractApiError(err, 'Gagal mengirim Pop-up Information.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final activeAnn = ref.watch(ownerOverviewProvider).valueOrNull?.activeAnnouncement;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.segmentSlate,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pop-up Information', style: AppTypography.titleLg),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      SolarIconsOutline.closeCircle,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              Text(
                'Tempel draft teks pengumuman dari Bot Telegram untuk tampil real-time di semua layar pembeli.',
                style: AppTypography.bodySm,
              ),
              if (activeAnn != null && activeAnn.isActive) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Aktif sekarang: ${activeAnn.title}', style: AppTypography.labelMd),
                            const SizedBox(height: 2),
                            Text(
                              activeAnn.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyXs,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(ownerRepositoryProvider)
                              .toggleAnnouncement(activeAnn.id, false);
                          ref.read(activeAnnouncementProvider.notifier).state = null;
                          ref.invalidate(ownerOverviewProvider);
                        },
                        child: const Text(
                          'Matikan',
                          style: TextStyle(color: AppColors.statusDanger),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Tingkat Informasi', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ('info', 'Info'),
                  ('warning', 'Peringatan'),
                  ('error', 'Gangguan'),
                ].map((pair) {
                  final active = _severity == pair.$1;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: pair.$1 == 'error' ? 0 : 8),
                      child: InkWell(
                        onTap: () => setState(() => _severity = pair.$1),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.textPrimary
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            pair.$2,
                            style: AppTypography.labelSm.copyWith(
                              color: active
                                  ? AppColors.onPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text('Judul Pengumuman', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Pemeliharaan Server WhatsApp',
                ),
              ),
              const SizedBox(height: 14),
              Text('Isi Pengumuman', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              TextField(
                controller: _bodyCtrl,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Tempel teks dari Bot Telegram di sini...',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.statusDanger,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Text('Kirim Pop-up ke Semua Pembeli'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
