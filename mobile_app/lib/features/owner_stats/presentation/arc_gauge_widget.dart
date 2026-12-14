import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ArcGaugeWidget extends StatelessWidget {
  final int percentage;
  final String caption;

  const ArcGaugeWidget({
    super.key,
    required this.percentage,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100);
    return SizedBox(
      width: 200,
      height: 162,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(200, 162),
            painter: _HorseshoePainter(progress: clamped / 100),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$clamped%',
                  style: AppTypography.headlineLg.copyWith(
                    fontFeatures: AppTypography.tabularNums,
                  ),
                ),
                const SizedBox(height: 2),
                Text(caption, style: AppTypography.bodyXs),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HorseshoePainter extends CustomPainter {
  final double progress;
  const _HorseshoePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = (150 * math.pi) / 180;
    const sweepTotal = (240 * math.pi) / 180;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height * 0.56),
      radius: 74,
    );

    final trackPaint = Paint()
      ..color = AppColors.barMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);
    canvas.drawArc(
      rect,
      startAngle,
      sweepTotal * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HorseshoePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
