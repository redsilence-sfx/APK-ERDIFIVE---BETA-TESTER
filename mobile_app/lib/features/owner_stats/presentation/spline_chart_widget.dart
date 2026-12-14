import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class SplineChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> dailySeries;

  const SplineChartWidget({super.key, required this.dailySeries});

  String _dayShort(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final visible = dailySeries.length > 7
        ? dailySeries.sublist(dailySeries.length - 7)
        : dailySeries;

    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Belum ada aktivitas pengiriman minggu ini.',
          style: AppTypography.bodySm,
        ),
      );
    }

    final spots = List<FlSpot>.generate(visible.length, (i) {
      final count = (int.tryParse('${visible[i]['count']}') ?? 0).toDouble();
      return FlSpot(i.toDouble(), count);
    });

    final maxY = spots
        .map((s) => s.y)
        .fold<double>(4, (prev, curr) => curr > prev ? curr : prev);

    return Column(
      children: [
        SizedBox(
          height: 112,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY * 1.25,
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: false,
                verticalInterval: 1,
                getDrawingVerticalLine: (_) => const FlLine(
                  color: AppColors.barMuted,
                  strokeWidth: 1,
                  dashArray: [3, 3],
                ),
              ),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => AppColors.textPrimary,
                  getTooltipItems: (items) => items.map((spot) {
                    return LineTooltipItem(
                      '${spot.y.toInt()} pesan',
                      AppTypography.bodyXs.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.35,
                  color: AppColors.textPrimary,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, _) =>
                        spot.x == spots.last.x,
                    getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4,
                      color: AppColors.textPrimary,
                      strokeWidth: 2,
                      strokeColor: AppColors.surfaceCard,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: visible.map((e) {
            return Expanded(
              child: Text(
                _dayShort(e['date']?.toString() ?? ''),
                textAlign: TextAlign.center,
                style: AppTypography.bodyXs,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
