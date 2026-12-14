import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';

class OwnerOverview {
  final int totalBuyers;
  final int activeBuyers;
  final int expiredBuyers;
  final int blacklistedBuyers;
  final int ownerOnlyTotal;
  final int ownerOnlyConnected;
  final int globalTotal;
  final int globalConnected;
  final int totalOnlineSenders;
  final int todayMessagesSent;
  final AnnouncementModel? activeAnnouncement;

  const OwnerOverview({
    required this.totalBuyers,
    required this.activeBuyers,
    required this.expiredBuyers,
    required this.blacklistedBuyers,
    required this.ownerOnlyTotal,
    required this.ownerOnlyConnected,
    required this.globalTotal,
    required this.globalConnected,
    required this.totalOnlineSenders,
    required this.todayMessagesSent,
    this.activeAnnouncement,
  });

  factory OwnerOverview.fromJson(Map<String, dynamic> json) {
    final users = Map<String, dynamic>.from(json['users'] as Map? ?? {});
    final senders = Map<String, dynamic>.from(json['senders'] as Map? ?? {});
    return OwnerOverview(
      totalBuyers: int.tryParse('${users['total_buyers']}') ?? 0,
      activeBuyers: int.tryParse('${users['active']}') ?? 0,
      expiredBuyers: int.tryParse('${users['expired']}') ?? 0,
      blacklistedBuyers: int.tryParse('${users['blacklisted']}') ?? 0,
      ownerOnlyTotal: int.tryParse('${senders['owner_only_total']}') ?? 0,
      ownerOnlyConnected: int.tryParse('${senders['owner_only_connected']}') ?? 0,
      globalTotal: int.tryParse('${senders['global_total']}') ?? 0,
      globalConnected: int.tryParse('${senders['global_connected']}') ?? 0,
      totalOnlineSenders: int.tryParse('${senders['total_online']}') ?? 0,
      todayMessagesSent: int.tryParse('${json['today_messages_sent']}') ?? 0,
      activeAnnouncement: json['active_announcement'] is Map
          ? AnnouncementModel.fromJson(
              Map<String, dynamic>.from(json['active_announcement'] as Map),
            )
          : null,
    );
  }
}

class OwnerStatsData {
  final int totalBuyers;
  final int activeBuyers;
  final int blacklistedBuyers;
  final int successRate;
  final int activeBuyerRatio;
  final int globalSenderRatio;
  final int totalMessagesSent;
  final List<Map<String, dynamic>> dailySeries;

  const OwnerStatsData({
    required this.totalBuyers,
    required this.activeBuyers,
    required this.blacklistedBuyers,
    required this.successRate,
    required this.activeBuyerRatio,
    required this.globalSenderRatio,
    required this.totalMessagesSent,
    required this.dailySeries,
  });

  factory OwnerStatsData.fromJson(Map<String, dynamic> json) {
    final users = Map<String, dynamic>.from(json['users'] as Map? ?? {});
    final totals = Map<String, dynamic>.from(json['totals'] as Map? ?? {});
    return OwnerStatsData(
      totalBuyers: int.tryParse('${users['total_buyers']}') ?? 0,
      activeBuyers: int.tryParse('${users['active']}') ?? 0,
      blacklistedBuyers: int.tryParse('${users['blacklisted']}') ?? 0,
      successRate: int.tryParse('${totals['success_rate']}') ?? 100,
      activeBuyerRatio: int.tryParse('${totals['active_buyer_ratio']}') ?? 100,
      globalSenderRatio: int.tryParse('${totals['global_sender_ratio']}') ?? 0,
      totalMessagesSent: int.tryParse('${totals['total_messages_sent']}') ?? 0,
      dailySeries: (json['daily_series'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}

class OwnerRepository {
  final Dio _dio;

  OwnerRepository(this._dio);

  Future<OwnerOverview> getOverview() async {
    final res = await _dio.get('/api/owner/overview');
    return OwnerOverview.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<OwnerStatsData> getStats({String range = '7d'}) async {
    final res = await _dio.get('/api/owner/stats', queryParameters: {'range': range});
    return OwnerStatsData.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<List<Map<String, dynamic>>> listUsers({String status = 'all', String q = ''}) async {
    final res = await _dio.get(
      '/api/owner/users',
      queryParameters: {'status': status, if (q.isNotEmpty) 'q': q},
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['users'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> blacklistUser(String userId, {String reason = 'MANUAL_OWNER_BLACKLIST'}) async {
    await _dio.post('/api/owner/users/$userId/blacklist', data: {'reason': reason});
  }

  Future<void> unblacklistUser(
    String userId, {
    required String packageType,
    bool resetDevice = false,
  }) async {
    await _dio.post(
      '/api/owner/users/$userId/unblacklist',
      data: {'package_type': packageType, 'reset_device': resetDevice},
    );
  }

  Future<List<Map<String, dynamic>>> listActivities() async {
    final res = await _dio.get('/api/owner/activities');
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['activities'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<AnnouncementModel>> listAnnouncements() async {
    final res = await _dio.get('/api/owner/announcements');
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['announcements'] as List? ?? [])
        .map((e) => AnnouncementModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> createAnnouncement({
    required String title,
    required String body,
    required String severity,
    bool isActive = true,
  }) async {
    await _dio.post(
      '/api/owner/announcements',
      data: {
        'title': title,
        'body': body,
        'severity': severity,
        'is_active': isActive,
      },
    );
  }

  Future<void> toggleAnnouncement(String id, bool isActive) async {
    await _dio.patch('/api/owner/announcements/$id', data: {'is_active': isActive});
  }
}

final ownerRepositoryProvider = Provider<OwnerRepository>((ref) {
  return OwnerRepository(ref.watch(dioClientProvider).dio);
});

final ownerOverviewProvider = FutureProvider<OwnerOverview>((ref) {
  return ref.watch(ownerRepositoryProvider).getOverview();
});

final ownerStatsProvider = FutureProvider<OwnerStatsData>((ref) {
  return ref.watch(ownerRepositoryProvider).getStats();
});

final ownerActivitiesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(ownerRepositoryProvider).listActivities();
});

final ownerSearchQueryProvider = StateProvider<String>((ref) => '');
final ownerUsersFilterProvider = StateProvider<String>((ref) => 'all');

final ownerUsersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  final status = ref.watch(ownerUsersFilterProvider);
  final q = ref.watch(ownerSearchQueryProvider);
  return ref.watch(ownerRepositoryProvider).listUsers(status: status, q: q);
});
