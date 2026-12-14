import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';
import '../../auth/data/auth_models.dart';

class DailyPoint {
  final String date;
  final int count;

  const DailyPoint({required this.date, required this.count});

  factory DailyPoint.fromJson(Map<String, dynamic> json) {
    return DailyPoint(
      date: json['date']?.toString() ?? '',
      count: int.tryParse('${json['count']}') ?? 0,
    );
  }
}

class HomeDashboardData {
  final UserProfile user;
  final int sendersTotal;
  final int sendersActive;
  final String range;
  final List<DailyPoint> chart;
  final List<Map<String, dynamic>> recentJobs;

  const HomeDashboardData({
    required this.user,
    required this.sendersTotal,
    required this.sendersActive,
    required this.range,
    required this.chart,
    required this.recentJobs,
  });

  int get totalMessagesInRange =>
      chart.fold<int>(0, (sum, item) => sum + item.count);

  factory HomeDashboardData.fromJson(Map<String, dynamic> json) {
    final chartList = (json['chart'] as List? ?? [])
        .map((e) => DailyPoint.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final recentList = (json['recent_jobs'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return HomeDashboardData(
      user: UserProfile.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
      sendersTotal: int.tryParse('${json['senders_total']}') ?? 0,
      sendersActive: int.tryParse('${json['senders_active']}') ?? 0,
      range: json['range']?.toString() ?? '7d',
      chart: chartList,
      recentJobs: recentList,
    );
  }
}

final homeRangeProvider = StateProvider<String>((ref) => '7d');

final homeDashboardProvider = FutureProvider<HomeDashboardData>((ref) async {
  final range = ref.watch(homeRangeProvider);
  final dio = ref.watch(dioClientProvider).dio;
  final res = await dio.get('/api/dashboard/home', queryParameters: {'range': range});
  return HomeDashboardData.fromJson(Map<String, dynamic>.from(res.data as Map));
});
