import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navbar_switcher_sheet.dart';
import '../../auth/presentation/auth_provider.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final navMode = ref.watch(navbarModeProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
        children: [
          Text('Akun & Pengaturan', style: AppTypography.titleLg),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    SolarIconsBold.userRounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '@${user?.username ?? '-'}',
                        style: AppTypography.headlineSm,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user?.isOwner == true ? 'Owner' : 'Pembeli'} · Masa aktif: ${user?.remainingLabel ?? '-'}',
                        style: AppTypography.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _ActionTile(
            icon: SolarIconsOutline.tuning_2,
            title: 'Gaya Navigasi',
            subtitle: navMode == NavbarMode.expandingPill
                ? 'Mode 1: Expanding-Pill Matte Black'
                : 'Mode 2: Curved Radial Arc',
            onTap: () => showNavbarSwitcherSheet(context),
          ),
          if (user?.isOwner == true) ...[
            const SizedBox(height: 10),
            _ActionTile(
              icon: SolarIconsOutline.graphUp,
              title: 'Statistik Owner',
              subtitle: 'Pantau blacklist, sender global, dan aktivitas pembeli',
              onTap: () => context.go('/owner/stats'),
            ),
          ],
          const SizedBox(height: 10),
          _ActionTile(
            icon: SolarIconsOutline.history,
            title: 'Riwayat Pesan',
            subtitle: 'Lihat status pengiriman salam terbaru',
            onTap: () => context.go('/history'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.statusDanger,
                side: BorderSide(
                  color: AppColors.statusDanger.withValues(alpha: 0.4),
                ),
                shape: const StadiumBorder(),
              ),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(SolarIconsOutline.logout_2, size: 19),
              label: const Text('Keluar Akun'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderHairline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textPrimary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMd),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.bodySm),
                ],
              ),
            ),
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
