import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  const AppTypography._();

  static TextStyle _base({
    required double size,
    required double height,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: fontFeatures,
    );
  }

  static final TextStyle headlineLg = _base(
    size: 30,
    height: 36,
    weight: FontWeight.w600,
    letterSpacing: -0.6,
  );

  static final TextStyle headlineMd = _base(
    size: 24,
    height: 30,
    weight: FontWeight.w600,
    letterSpacing: -0.36,
  );

  static final TextStyle headlineSm = _base(
    size: 16,
    height: 22,
    weight: FontWeight.w600,
    letterSpacing: -0.16,
  );

  static final TextStyle titleLg = _base(
    size: 20,
    height: 26,
    weight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  static final TextStyle titleMd = _base(
    size: 15,
    height: 20,
    weight: FontWeight.w500,
  );

  static final TextStyle bodyMd = _base(size: 14, height: 22);

  static final TextStyle bodySm = _base(
    size: 12,
    height: 18,
    color: AppColors.textSecondary,
  );

  static final TextStyle bodyXs = _base(
    size: 11,
    height: 14,
    weight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static final TextStyle labelLg = _base(
    size: 15,
    height: 20,
    weight: FontWeight.w700,
  );

  static final TextStyle labelMd = _base(
    size: 13,
    height: 18,
    weight: FontWeight.w500,
  );

  static final TextStyle labelSm = _base(
    size: 12,
    height: 16,
    weight: FontWeight.w500,
  );

  static const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];
}
