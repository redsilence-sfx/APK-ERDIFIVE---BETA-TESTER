import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

Future<void> showSuccessPopup(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      backgroundColor: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderNav),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 310),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.statusSuccessBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  SolarIconsBold.checkCircle,
                  color: AppColors.statusSuccess,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text('Success', style: AppTypography.titleLg),
              const SizedBox(height: 6),
              Text(
                'Pesan salam berhasil dijadwalkan',
                textAlign: TextAlign.center,
                style: AppTypography.bodySm,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Selesai'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
