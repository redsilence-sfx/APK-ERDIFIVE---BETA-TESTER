import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../sender/presentation/add_sender_pairing_sheet.dart';
import '../data/owner_provider.dart';
import 'blacklist_sheet.dart';
import 'popup_creator_sheet.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overviewAsync = ref.watch(ownerOverviewProvider);

    return ColoredBox(
      color: AppColors.bgObsidian,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.textPrimary,
          backgroundColor: AppColors.surfaceCard,
          onRefresh: () async {
            ref.invalidate(ownerOverviewProvider);
            await ref.read(ownerOverviewProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
            children: [
              // 1. Top Bar: Owner Avatar + Search + QR & Bell
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceObsidian,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderNav),
                    ),
                    child: const Icon(
                      SolarIconsBold.user,
                      size: 17,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: _searchCtrl,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (q) => showBlacklistManagerSheet(
                          context,
                          initialQuery: q.trim(),
                        ),
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari username pembeli...',
                          filled: true,
                          fillColor: AppColors.surfaceCard,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          prefixIcon: const Icon(
                            SolarIconsOutline.magnifier,
                            size: 16,
                            color: AppColors.textSecondary,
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
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Pairing QR cepat',
                    onPressed: () => showAddSenderPairingSheet(
                      context,
                      isOwner: true,
                      initialScope: 'global',
                    ),
                    icon: const Icon(
                      SolarIconsOutline.qrCode,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Statistik Owner',
                    onPressed: () => context.go('/owner/stats'),
                    icon: const Icon(
                      SolarIconsOutline.graphUp,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              overviewAsync.when(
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
                    color: AppColors.surfaceObsidian,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gagal memuat dashboard owner', style: AppTypography.headlineSm),
                      const SizedBox(height: 6),
                      Text(extractApiError(err), style: AppTypography.bodySm),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(ownerOverviewProvider),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
                data: (ov) => Column(
                  children: [
                    // 2. Hero Metallic Dark Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.borderHairline),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1B1C20),
                            Color(0xFF151619),
                            Color(0xFF111215),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Owner Panel', style: AppTypography.titleMd),
                                  const SizedBox(height: 2),
                                  Text('Admin erdifive', style: AppTypography.bodySm),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Tambah sender cepat',
                                onPressed: () => showAddSenderPairingSheet(
                                  context,
                                  isOwner: true,
                                  initialScope: 'global',
                                ),
                                icon: const Icon(
                                  SolarIconsOutline.addSquare,
                                  size: 22,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '${ov.activeBuyers} User Aktif',
                            style: AppTypography.headlineMd.copyWith(
                              fontFeatures: AppTypography.tabularNums,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${ov.globalConnected} Sender Global Online',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySm,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.textPrimary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AppColors.borderNav),
                                ),
                                child: Text(
                                  'OWNER',
                                  style: AppTypography.bodyXs.copyWith(
                                    color: AppColors.textPrimary,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. 2-Column Bento Row: Aktivitas Pembeli & User Blacklist
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => context.go('/owner/stats'),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceObsidian,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.borderHairline),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Aktivitas Pembeli', style: AppTypography.labelMd),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${ov.todayMessagesSent} pesan hari ini',
                                          style: AppTypography.bodyXs,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 4,
                                          child: Container(
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: AppColors.textPrimary,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Container(
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: AppColors.textSecondary,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Container(
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: AppColors.statusSuccess,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: AppColors.segmentSlate,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () => showBlacklistManagerSheet(
                                context,
                                initialFilter: 'blacklisted',
                              ),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceObsidian,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.borderHairline),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('User Blacklist', style: AppTypography.labelMd),
                                    const SizedBox(height: 18),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.statusDangerBg,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.statusDanger.withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              color: AppColors.statusDanger,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              '${ov.blacklistedBuyers} Terblokir',
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodyXs.copyWith(
                                                color: AppColors.textPrimary,
                                                fontFeatures: AppTypography.tabularNums,
                                              ),
                                            ),
                                          ),
                                        ],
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
                    const SizedBox(height: 14),

                    // 4. Controls & Sender Row
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 48,
                            child: Column(
                              children: [
                                _SquareIconBtn(
                                  tooltip: 'QR Pairing Sender',
                                  icon: SolarIconsOutline.qrCode,
                                  onTap: () => showAddSenderPairingSheet(
                                    context,
                                    isOwner: true,
                                    initialScope: 'owner_only',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _SquareIconBtn(
                                  tooltip: 'Tambah Sender Global',
                                  icon: SolarIconsOutline.addCircle,
                                  onTap: () => showAddSenderPairingSheet(
                                    context,
                                    isOwner: true,
                                    initialScope: 'global',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _OwnerSenderCard(
                              icon: SolarIconsOutline.lockKeyhole,
                              title: 'Sender Only Owner',
                              subtitle:
                                  '${ov.ownerOnlyConnected}/${ov.ownerOnlyTotal} online',
                              onTap: () => showAddSenderPairingSheet(
                                context,
                                isOwner: true,
                                initialScope: 'owner_only',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _OwnerSenderCard(
                              icon: SolarIconsOutline.global,
                              title: 'Sender Global',
                              subtitle:
                                  '${ov.globalConnected}/${ov.globalTotal} online',
                              onTap: () => showAddSenderPairingSheet(
                                context,
                                isOwner: true,
                                initialScope: 'global',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 5. Bottom Wide Banner Card: Pop-up Information
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceObsidian,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pop-up Information', style: AppTypography.titleMd),
                                const SizedBox(height: 4),
                                Text(
                                  'Umumkan kendala sistem atau info penting ke semua pembeli',
                                  style: AppTypography.bodyXs,
                                ),
                                const SizedBox(height: 12),
                                InkWell(
                                  onTap: () => showPopupCreatorSheet(context),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.barMuted,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: AppColors.borderNav),
                                    ),
                                    child: Text(
                                      'Buat Pop-up',
                                      style: AppTypography.bodyXs.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 78,
                            height: 78,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.borderNav),
                                    gradient: const RadialGradient(
                                      center: Alignment(-0.35, -0.4),
                                      colors: [
                                        Color(0x28F5F6F8),
                                        Color(0x108E929B),
                                        Color(0xD90B0B0D),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 4,
                                  bottom: 4,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.navCapsule,
                                      border: Border.all(color: AppColors.borderNav),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _SquareIconBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceObsidian,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderHairline),
          ),
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _OwnerSenderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OwnerSenderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceObsidian,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderHairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfacePill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderHairline),
              ),
              child: Icon(icon, size: 18, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Text(title, style: AppTypography.labelMd),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTypography.bodyXs),
          ],
        ),
      ),
    );
  }
}
