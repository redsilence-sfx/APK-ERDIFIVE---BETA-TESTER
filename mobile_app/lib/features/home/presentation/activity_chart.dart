import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/home_provider.dart';

class HomeActivityChart extends StatelessWidget {
  final String selectedRange;
  final ValueChanged<String> onRangeChanged;
  final List<DailyPoint> points;
  final int totalMessages;

  const HomeActivityChart({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
    required this.points,
    required this.totalMessages,
  });

  String _shortDay(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return '-';
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final visible = points.length > 7
        ? points.sublist(points.length - 7)
        : points;
    var maxCount = 0;
    var peakIndex = -1;
    for (var i = 0; i < visible.length; i++) {
      if (visible[i].count > maxCount) {
        maxCount = visible[i].count;
        peakIndex = i;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Aktivitas', style: AppTypography.headlineSm),
            Row(
              children: ['7d', '15d', '30d'].map((r) {
                final active = r == selectedRange;
                return InkWell(
                  onTap: () => onRangeChanged(r),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text(
                      r,
                      style: AppTypography.labelSm.copyWith(
                        color: active
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '$totalMessages Pesan',
          style: AppTypography.headlineMd.copyWith(
            fontFeatures: AppTypography.tabularNums,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Total terkirim pada rentang $selectedRange',
          style: AppTypography.bodySm,
        ),
        const SizedBox(height: 22),
        if (visible.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderHairline),
            ),
            child: Text(
              'Belum ada pengiriman pesan pada rentang ini.',
              style: AppTypography.bodySm,
            ),
          )
        else
          SizedBox(
            height: 124,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(visible.length, (i) {
                final item = visible[i];
                final isPeak = i == peakIndex && maxCount > 0;
                final ratio = maxCount == 0 ? 0.14 : (item.count / maxCount);
                final barHeight = (ratio * 72).clamp(12.0, 72.0);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isPeak)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.barActive,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${item.count}',
                              style: AppTypography.bodyXs.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTypography.tabularNums,
                              ),
                            ),
                          ),
                        Container(
                          width: double.infinity,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: isPeak
                                ? AppColors.barActive
                                : AppColors.barMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _shortDay(item.date),
                          style: AppTypography.bodyXs.copyWith(
                            color: isPeak
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
