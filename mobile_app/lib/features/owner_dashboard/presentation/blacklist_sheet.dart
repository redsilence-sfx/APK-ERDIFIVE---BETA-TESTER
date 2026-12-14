import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/owner_provider.dart';

Future<void> showBlacklistManagerSheet(
  BuildContext context, {
  String initialFilter = 'all',
  String initialQuery = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (_) => _BlacklistManagerSheet(
      initialFilter: initialFilter,
      initialQuery: initialQuery,
    ),
  );
}

class _BlacklistManagerSheet extends ConsumerStatefulWidget {
  final String initialFilter;
  final String initialQuery;

  const _BlacklistManagerSheet({
    required this.initialFilter,
    required this.initialQuery,
  });

  @override
  ConsumerState<_BlacklistManagerSheet> createState() =>
      _BlacklistManagerSheetState();
}

class _BlacklistManagerSheetState
    extends ConsumerState<_BlacklistManagerSheet> {
  late final TextEditingController _searchCtrl;
  String? _busyUserId;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ownerUsersFilterProvider.notifier).state = widget.initialFilter;
      ref.read(ownerSearchQueryProvider.notifier).state = widget.initialQuery;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openUnblacklistDialog(Map<String, dynamic> buyer) async {
    var selectedPkg = '1minggu';
    var resetDevice = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Buka Blacklist @${buyer['username']}', style: AppTypography.headlineSm),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih durasi paket baru:', style: AppTypography.bodySm),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('1 Minggu'),
                      selected: selectedPkg == '1minggu',
                      onSelected: (_) => setLocal(() => selectedPkg = '1minggu'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('1 Bulan'),
                      selected: selectedPkg == '1bulan',
                      onSelected: (_) => setLocal(() => selectedPkg = '1bulan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: resetDevice,
                onChanged: (v) => setLocal(() => resetDevice = v ?? false),
                title: Text('Reset Device Lock (ganti HP)', style: AppTypography.bodySm),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 42)),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Aktifkan'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _busyUserId = buyer['id'].toString());
    try {
      await ref.read(ownerRepositoryProvider).unblacklistUser(
            buyer['id'].toString(),
            packageType: selectedPkg,
            resetDevice: resetDevice,
          );
      ref.invalidate(ownerUsersProvider);
      ref.invalidate(ownerOverviewProvider);
      ref.invalidate(ownerStatsProvider);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(err))));
      }
    } finally {
      if (mounted) setState(() => _busyUserId = null);
    }
  }

  Future<void> _blacklist(Map<String, dynamic> buyer) async {
    setState(() => _busyUserId = buyer['id'].toString());
    try {
      await ref.read(ownerRepositoryProvider).blacklistUser(buyer['id'].toString());
      ref.invalidate(ownerUsersProvider);
      ref.invalidate(ownerOverviewProvider);
      ref.invalidate(ownerStatsProvider);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(err))));
      }
    } finally {
      if (mounted) setState(() => _busyUserId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(ownerUsersFilterProvider);
    final usersAsync = ref.watch(ownerUsersProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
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
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Kelola Pembeli & Blacklist', style: AppTypography.titleLg),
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
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (val) =>
                    ref.read(ownerSearchQueryProvider.notifier).state = val,
                decoration: const InputDecoration(
                  hintText: 'Cari username pembeli...',
                  prefixIcon: Icon(
                    SolarIconsOutline.magnifier,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ('all', 'Semua'),
                    ('active', 'Aktif'),
                    ('expired', 'Expired'),
                    ('blacklisted', 'Blacklist'),
                  ].map((pair) {
                    final active = filter == pair.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => ref
                            .read(ownerUsersFilterProvider.notifier)
                            .state = pair.$1,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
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
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: usersAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  error: (err, _) => Center(
                    child: Text(extractApiError(err), style: AppTypography.bodySm),
                  ),
                  data: (users) {
                    if (users.isEmpty) {
                      return Center(
                        child: Text(
                          'Belum ada pembeli pada filter ini. Buat akun lewat Bot Telegram /create_key.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm,
                        ),
                      );
                    }
                    return ListView.separated(
                      controller: scrollController,
                      itemCount: users.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final buyer = users[index];
                        final status = buyer['account_status']?.toString() ?? 'active';
                        final isBlocked = status == 'blacklisted';
                        final isBusy = _busyUserId == buyer['id'].toString();

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '@${buyer['username']}',
                                      style: AppTypography.titleMd,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Paket: ${buyer['package_type'] ?? '-'} · Status: $status',
                                      style: AppTypography.bodyXs.copyWith(
                                        color: isBlocked
                                            ? AppColors.statusDanger
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isBusy)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              else if (isBlocked || status == 'expired')
                                TextButton(
                                  onPressed: () => _openUnblacklistDialog(buyer),
                                  child: Text(
                                    isBlocked ? 'Unblacklist' : 'Perpanjang',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.statusSuccess,
                                    ),
                                  ),
                                )
                              else
                                TextButton(
                                  onPressed: () => _blacklist(buyer),
                                  child: Text(
                                    'Blacklist',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.statusDanger,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
