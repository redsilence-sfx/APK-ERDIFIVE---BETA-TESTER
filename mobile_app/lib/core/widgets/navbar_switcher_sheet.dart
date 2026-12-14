import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solar_icons/solar_icons.dart';
import '../providers/core_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

Future<void> showNavbarSwitcherSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (_) => const _NavbarSwitcherContent(),
  );
}

class _NavbarSwitcherContent extends ConsumerWidget {
  const _NavbarSwitcherContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(navbarModeProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
            const SizedBox(height: 18),
            Text('Gaya Navigasi', style: AppTypography.titleLg),
            const SizedBox(height: 4),
            Text(
              'Pilih tampilan navigasi yang paling nyaman digunakan.',
              style: AppTypography.bodySm,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _NavbarPreviewCard(
                    title: 'Expanding Pill',
                    subtitle: 'Kapsul matte bawah',
                    selected: mode == NavbarMode.expandingPill,
                    accentColor: AppColors.textPrimary,
                    preview: _ExpandingPillMiniPreview(),
                    onTap: () {
                      ref
                          .read(navbarModeProvider.notifier)
                          .setMode(NavbarMode.expandingPill);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NavbarPreviewCard(
                    title: 'Curved Arc',
                    subtitle: 'Menu lengkung kanan',
                    selected: mode == NavbarMode.curvedArc,
                    accentColor: AppColors.arcLavender,
                    preview: _CurvedArcMiniPreview(),
                    onTap: () {
                      ref
                          .read(navbarModeProvider.notifier)
                          .setMode(NavbarMode.curvedArc);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavbarPreviewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final Color accentColor;
  final Widget preview;
  final VoidCallback onTap;

  const _NavbarPreviewCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accentColor,
    required this.preview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accentColor : AppColors.borderHairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 82, width: double.infinity, child: preview),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (selected)
                  Icon(
                    SolarIconsBold.checkCircle,
                    size: 18,
                    color: accentColor,
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTypography.bodyXs),
          ],
        ),
      ),
    );
  }
}

class _ExpandingPillMiniPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderHairline),
      ),
      padding: const EdgeInsets.all(8),
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.navCapsule,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.borderNav),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.navActivePill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(SolarIconsBold.home2, size: 10, color: AppColors.textWhite),
                  SizedBox(width: 4),
                  SizedBox(width: 16, height: 4, child: ColoredBox(color: AppColors.textWhite)),
                ],
              ),
            ),
            const Icon(SolarIconsOutline.plain2, size: 11, color: AppColors.navInactiveIcon),
            const Icon(SolarIconsOutline.smartphone, size: 11, color: AppColors.navInactiveIcon),
            const Icon(SolarIconsOutline.userRounded, size: 11, color: AppColors.navInactiveIcon),
          ],
        ),
      ),
    );
  }
}

class _CurvedArcMiniPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderHairline),
      ),
      padding: const EdgeInsets.all(8),
      child: Stack(
        children: [
          Positioned(
            right: 8,
            top: 6,
            child: Container(
              width: 26,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 26,
            child: Container(
              width: 48,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.arcLavender,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              width: 26,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
