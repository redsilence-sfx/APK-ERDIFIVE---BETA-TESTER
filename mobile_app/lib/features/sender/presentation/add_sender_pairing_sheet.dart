import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/sender_provider.dart';

Future<void> showAddSenderPairingSheet(
  BuildContext context, {
  required bool isOwner,
  String initialScope = 'personal',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (_) => _AddSenderPairingSheet(
      isOwner: isOwner,
      initialScope: initialScope,
    ),
  );
}

class _AddSenderPairingSheet extends ConsumerStatefulWidget {
  final bool isOwner;
  final String initialScope;

  const _AddSenderPairingSheet({
    required this.isOwner,
    required this.initialScope,
  });

  @override
  ConsumerState<_AddSenderPairingSheet> createState() =>
      _AddSenderPairingSheetState();
}

class _AddSenderPairingSheetState
    extends ConsumerState<_AddSenderPairingSheet> {
  final _phoneCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  late String _scope;
  bool _loading = false;
  String? _error;
  PairingResult? _result;

  @override
  void initState() {
    super.initState();
    _scope = widget.isOwner ? widget.initialScope : 'personal';
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 9) {
      setState(() => _error = 'Masukkan nomor WhatsApp valid (contoh: 62812xxx).');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(senderRepositoryProvider).pairSender(
            phoneNumber: phone,
            label: _labelCtrl.text.trim().isEmpty
                ? 'Sender ${phone.substring(phone.length - 4)}'
                : _labelCtrl.text.trim(),
            scope: _scope,
          );
      ref.invalidate(sendersProvider);
      if (mounted) {
        setState(() {
          _result = res;
          _loading = false;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = extractApiError(err, 'Gagal memulai pairing sender.');
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                  Text('Tambah Sender WhatsApp', style: AppTypography.titleLg),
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
              if (_result == null) ...[
                const SizedBox(height: 12),
                if (widget.isOwner) ...[
                  Text('Tipe Sender', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _ScopeChip(
                        label: 'Pribadi',
                        selected: _scope == 'personal',
                        onTap: () => setState(() => _scope = 'personal'),
                      ),
                      const SizedBox(width: 8),
                      _ScopeChip(
                        label: 'Global',
                        selected: _scope == 'global',
                        onTap: () => setState(() => _scope = 'global'),
                      ),
                      const SizedBox(width: 8),
                      _ScopeChip(
                        label: 'Owner Only',
                        selected: _scope == 'owner_only',
                        onTap: () => setState(() => _scope = 'owner_only'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                Text('Nomor WhatsApp (628xxx)', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: '6281234567890'),
                ),
                const SizedBox(height: 14),
                Text('Label Sender (Opsional)', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _labelCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Sender Utama'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.statusDanger,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _pair,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text('Dapatkan Kode Pairing & QR'),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 14),
                Text(
                  'Buka WhatsApp di HP -> Perangkat Tertaut -> Tautkan Perangkat -> masukkan kode di bawah atau pindai QR.',
                  style: AppTypography.bodySm,
                ),
                const SizedBox(height: 16),
                if (_result!.pairingCode != null &&
                    _result!.pairingCode!.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Column(
                      children: [
                        Text('Kode Pairing 8 Digit', style: AppTypography.bodyXs),
                        const SizedBox(height: 8),
                        SelectableText(
                          _result!.pairingCode!,
                          style: AppTypography.headlineMd.copyWith(
                            letterSpacing: 3,
                            fontFeatures: AppTypography.tabularNums,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderNav),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: _result!.pairingCode!),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Kode pairing disalin.'),
                              ),
                            );
                          },
                          icon: const Icon(SolarIconsOutline.copy, size: 16),
                          label: const Text('Salin Kode'),
                        ),
                      ],
                    ),
                  ),
                if (_result!.qr != null && _result!.qr!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.textWhite,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: QrImageView(
                        data: _result!.qr!,
                        size: 180,
                        backgroundColor: AppColors.textWhite,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ScopeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.textPrimary : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.borderHairline),
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
