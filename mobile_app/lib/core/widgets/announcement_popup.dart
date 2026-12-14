import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import '../providers/core_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class AnnouncementPopup extends StatelessWidget {
  final AnnouncementModel announcement;
  final VoidCallback onDismiss;

  const AnnouncementPopup({
    super.key,
    required this.announcement,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent;
    final Color accentBg;
    final IconData icon;
    final String badgeText;

    switch (announcement.severity) {
      case 'error':
        accent = AppColors.statusDanger;
        accentBg = AppColors.statusDangerBg;
        icon = SolarIconsBold.dangerTriangle;
        badgeText = 'Gangguan Sistem';
        break;
      case 'warning':
        accent = AppColors.statusWarning;
        accentBg = AppColors.statusWarningBg;
        icon = SolarIconsBold.dangerCircle;
        badgeText = 'Peringatan';
        break;
      default:
        accent = AppColors.textPrimary;
        accentBg = AppColors.surfaceElevated;
        icon = SolarIconsBold.infoCircle;
        badgeText = 'Informasi';
    }

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderNav),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(badgeText, style: AppTypography.bodyXs.copyWith(color: accent)),
                      const SizedBox(height: 2),
                      Text(announcement.title, style: AppTypography.headlineSm),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              announcement.body,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: onDismiss,
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
