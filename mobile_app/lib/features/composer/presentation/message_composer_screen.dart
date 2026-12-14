import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../home/data/home_provider.dart';
import '../../sender/data/sender_provider.dart';
import '../data/composer_provider.dart';
import 'success_popup.dart';

class MessageComposerScreen extends ConsumerStatefulWidget {
  const MessageComposerScreen({super.key});

  @override
  ConsumerState<MessageComposerScreen> createState() =>
      _MessageComposerScreenState();
}

class _MessageComposerScreenState extends ConsumerState<MessageComposerScreen> {
  final _targetCtrl = TextEditingController();
  final _delayCtrl = TextEditingController(text: '10');
  final _greetingCtrl = TextEditingController(
    text: 'Assalamualaikum, halo kak! Semoga harinya menyenangkan dan lancar terus ya.',
  );

  int _repeatCount = 2;
  String _selectedScope = 'global';
  String? _selectedSenderId;
  String _delayUnit = 'seconds';
  bool _usePreset = true;
  String? _selectedPresetId = 'salam_hangat';
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _targetCtrl.dispose();
    _delayCtrl.dispose();
    _greetingCtrl.dispose();
    super.dispose();
  }

  String _scopeTitle(String scope) {
    switch (scope) {
      case 'owner_only':
        return 'Owner';
      case 'personal':
        return 'Pribadi';
      default:
        return 'Global';
    }
  }

  Future<void> _send(WaSender? activeSender) async {
    if (activeSender == null) {
      setState(() => _error = 'Pilih sender yang terhubung terlebih dahulu.');
      return;
    }
    final target = _targetCtrl.text.trim();
    if (target.length < 9) {
      setState(() => _error = 'Nomor target WhatsApp tidak valid (contoh: 628xxx).');
      return;
    }
    final delayVal = int.tryParse(_delayCtrl.text.trim()) ?? 0;
    if (delayVal < 1) {
      setState(() => _error = 'Durasi jeda minimal 1.');
      return;
    }
    final text = _greetingCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Teks pesan salam tidak boleh kosong.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(composerRepositoryProvider).sendGreeting(
            senderId: activeSender.id,
            targetNumber: target,
            greetingPreset: _usePreset ? _selectedPresetId : null,
            greetingText: text,
            repeatCount: _repeatCount,
            delayValue: delayVal,
            delayUnit: _delayUnit,
          );
      ref.invalidate(messageHistoryProvider);
      ref.invalidate(homeDashboardProvider);
      if (mounted) {
        setState(() => _sending = false);
        await showSuccessPopup(context);
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = extractApiError(err, 'Gagal mengirim pesan salam.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isOwner = user?.isOwner ?? false;
    final sendersAsync = ref.watch(sendersProvider);
    final presetsAsync = ref.watch(greetingPresetsProvider);

    final allSenders = sendersAsync.valueOrNull ?? const <WaSender>[];
    final scopedSenders =
        allSenders.where((s) => s.scope == _selectedScope).toList();
    WaSender? selectedSender;
    if (scopedSenders.isNotEmpty) {
      selectedSender = scopedSenders.firstWhere(
        (s) => s.id == _selectedSenderId,
        orElse: () => scopedSenders.firstWhere(
          (s) => s.isConnected,
          orElse: () => scopedSenders.first,
        ),
      );
    }

    final delayDisplay =
        '${_delayCtrl.text.trim().isEmpty ? '10' : _delayCtrl.text.trim()} ${_delayUnit == 'minutes' ? 'mnt' : 'dtk'}';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
        children: [
          // Top Bar
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Kirim Pesan',
                  style: AppTypography.headlineSm.copyWith(fontSize: 18),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => context.go('/history'),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Text(
                        'Riwayat',
                        style: AppTypography.bodyXs.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Card 1: 3-Column Summary Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _SummaryMetric(value: '$_repeatCount', label: 'Maks Pesan'),
                  const VerticalDivider(
                    width: 1,
                    color: AppColors.borderHairline,
                  ),
                  _SummaryMetric(value: delayDisplay, label: 'Durasi'),
                  const VerticalDivider(
                    width: 1,
                    color: AppColors.borderHairline,
                  ),
                  _SummaryMetric(
                    value: _scopeTitle(_selectedScope),
                    label: 'Sender',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Card 2: Jumlah Pengiriman (1x - 4x)
          _CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jumlah Pengiriman (Maks. 4)',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [1, 2, 3, 4].map((qty) {
                    final active = _repeatCount == qty;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: qty == 4 ? 0 : 10),
                        child: InkWell(
                          onTap: () => setState(() => _repeatCount = qty),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.textPrimary
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active
                                    ? AppColors.textPrimary
                                    : AppColors.borderHairline,
                              ),
                            ),
                            child: Text(
                              '${qty}x',
                              style: AppTypography.labelMd.copyWith(
                                color: active
                                    ? AppColors.onPrimary
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Card 3: Pilih Sumber Sender
          _CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Sumber Sender',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _SenderSourceBox(
                      label: 'Pribadi',
                      outlineIcon: SolarIconsOutline.smartphone,
                      boldIcon: SolarIconsBold.smartphone,
                      selected: _selectedScope == 'personal',
                      onTap: () => setState(() {
                        _selectedScope = 'personal';
                        _selectedSenderId = null;
                      }),
                    ),
                    const SizedBox(width: 10),
                    _SenderSourceBox(
                      label: 'Global',
                      outlineIcon: SolarIconsOutline.global,
                      boldIcon: SolarIconsBold.global,
                      selected: _selectedScope == 'global',
                      onTap: () => setState(() {
                        _selectedScope = 'global';
                        _selectedSenderId = null;
                      }),
                    ),
                    if (isOwner) ...[
                      const SizedBox(width: 10),
                      _SenderSourceBox(
                        label: 'Owner',
                        outlineIcon: SolarIconsOutline.shieldCheck,
                        boldIcon: SolarIconsBold.shieldCheck,
                        selected: _selectedScope == 'owner_only',
                        onTap: () => setState(() {
                          _selectedScope = 'owner_only';
                          _selectedSenderId = null;
                        }),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.borderHairline),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Nomor Aktif', style: AppTypography.bodyXs),
                    const SizedBox(width: 8),
                    if (scopedSenders.isEmpty)
                      Flexible(
                        child: Text(
                          'Belum ada sender ${_scopeTitle(_selectedScope)}',
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.statusDanger,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedSender?.id,
                            dropdownColor: AppColors.surfaceElevated,
                            isDense: true,
                            isExpanded: true,
                            items: scopedSenders.map((s) {
                              return DropdownMenuItem(
                                value: s.id,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: s.isConnected
                                            ? AppColors.statusSuccess
                                            : AppColors.statusDanger,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '+${s.phoneNumber}',
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.textPrimary,
                                          fontFeatures: AppTypography.tabularNums,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (v) =>
                                setState(() => _selectedSenderId = v),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Card 4: Toggle Template Salam Cepat
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        SolarIconsOutline.letter,
                        size: 19,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Template Salam Cepat',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _usePreset,
                  activeThumbColor: AppColors.onPrimary,
                  activeTrackColor: AppColors.textPrimary,
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: AppColors.surfaceElevated,
                  onChanged: (val) => setState(() => _usePreset = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Card 5: Detail Pengiriman
          _CardBox(
            child: Column(
              children: [
                // Row 1: Nomor Target
                Row(
                  children: [
                    Expanded(
                      child: Text('Nomor Target', style: AppTypography.bodySm),
                    ),
                    SizedBox(
                      width: 172,
                      height: 40,
                      child: TextField(
                        controller: _targetCtrl,
                        keyboardType: TextInputType.phone,
                        textAlign: TextAlign.right,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textPrimary,
                          fontFeatures: AppTypography.tabularNums,
                        ),
                        decoration: InputDecoration(
                          hintText: '628xxxxxxxxxx',
                          filled: true,
                          fillColor: AppColors.surfaceElevated,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(
                              color: AppColors.borderHairline,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(
                              color: AppColors.borderHairline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: AppColors.borderHairline),
                ),

                // Row 2: Atur Jumlah Stepper (locked 1..4)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Atur Jumlah', style: AppTypography.bodySm),
                        const SizedBox(width: 10),
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(999),
                                ),
                                onTap: _repeatCount > 1
                                    ? () => setState(() => _repeatCount--)
                                    : null,
                                child: const SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: Text(
                                      '-',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 20,
                                color: AppColors.borderHairline,
                              ),
                              InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(999),
                                ),
                                onTap: _repeatCount < 4
                                    ? () => setState(() => _repeatCount++)
                                    : null,
                                child: const SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: Text(
                                      '+',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$_repeatCount pesan',
                      style: AppTypography.labelMd.copyWith(
                        fontFeatures: AppTypography.tabularNums,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: AppColors.borderHairline),
                ),

                // Row 3: Durasi Jeda + Detik | Menit
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text('Durasi Jeda', style: AppTypography.bodySm),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 56,
                            height: 36,
                            child: TextField(
                              controller: _delayCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              onChanged: (_) => setState(() {}),
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textPrimary,
                                fontFeatures: AppTypography.tabularNums,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.surfaceElevated,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 6,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: const BorderSide(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: const BorderSide(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            height: 36,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.borderHairline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _UnitPill(
                                  label: 'Detik',
                                  active: _delayUnit == 'seconds',
                                  onTap: () =>
                                      setState(() => _delayUnit = 'seconds'),
                                ),
                                _UnitPill(
                                  label: 'Menit',
                                  active: _delayUnit == 'minutes',
                                  onTap: () =>
                                      setState(() => _delayUnit = 'minutes'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: AppColors.borderHairline),
                ),

                // Row 4: Model Pesan Ucapan
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Model Pesan Ucapan', style: AppTypography.bodySm),
                ),
                if (_usePreset && presetsAsync.hasValue) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: presetsAsync.value!.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final p = presetsAsync.value![idx];
                        final active = _selectedPresetId == p.id;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedPresetId = p.id;
                              _greetingCtrl.text = p.text;
                            });
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.textPrimary
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              p.label,
                              style: AppTypography.bodyXs.copyWith(
                                color: active
                                    ? AppColors.onPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: _greetingCtrl,
                  minLines: 2,
                  maxLines: 4,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan salam singkat...',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.borderHairline,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.borderHairline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: AppTypography.bodySm.copyWith(color: AppColors.statusDanger),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _sending ? null : () => _send(selectedSender),
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : const Text('Kirim Pesan Salam'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardBox extends StatelessWidget {
  final Widget child;
  const _CardBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: child,
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String value;
  final String label;
  const _SummaryMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleLg.copyWith(
              fontFeatures: AppTypography.tabularNums,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.bodyXs),
        ],
      ),
    );
  }
}

class _SenderSourceBox extends StatelessWidget {
  final String label;
  final IconData outlineIcon;
  final IconData boldIcon;
  final bool selected;
  final VoidCallback onTap;

  const _SenderSourceBox({
    required this.label,
    required this.outlineIcon,
    required this.boldIcon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.textPrimary : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.textPrimary : AppColors.borderHairline,
            ),
          ),
          child: Column(
            children: [
              Icon(
                selected ? boldIcon : outlineIcon,
                size: 20,
                color: selected ? AppColors.onPrimary : AppColors.textSecondary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.labelSm.copyWith(
                  color:
                      selected ? AppColors.onPrimary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _UnitPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTypography.bodyXs.copyWith(
            color: active ? AppColors.onPrimary : AppColors.textSecondary,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
