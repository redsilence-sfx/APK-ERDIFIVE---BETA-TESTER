import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/auth_interceptor.dart';
import '../network/dio_client.dart';
import '../services/auth_realtime_service.dart';
import '../services/device_id_service.dart';
import '../services/error_reporter_service.dart';

enum NavbarMode { expandingPill, curvedArc }

final deviceIdServiceProvider = Provider<DeviceIdService>((ref) {
  return DeviceIdService();
});

final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  return AuthInterceptor(ref.watch(deviceIdServiceProvider));
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(ref.watch(authInterceptorProvider));
});

final errorReporterProvider = Provider<ErrorReporterService>((ref) {
  return ErrorReporterService(ref.watch(dioClientProvider).dio);
});

final authRealtimeServiceProvider = Provider<AuthRealtimeService>((ref) {
  final service = AuthRealtimeService();
  ref.onDispose(service.disposeAll);
  return service;
});

class NavbarModeNotifier extends StateNotifier<NavbarMode> {
  static const _prefKey = 'erdifive_navbar_mode';

  NavbarModeNotifier() : super(NavbarMode.expandingPill) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'curvedArc') {
      state = NavbarMode.curvedArc;
    }
  }

  Future<void> setMode(NavbarMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      mode == NavbarMode.curvedArc ? 'curvedArc' : 'expandingPill',
    );
  }
}

final navbarModeProvider =
    StateNotifierProvider<NavbarModeNotifier, NavbarMode>((ref) {
  return NavbarModeNotifier();
});

class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final String severity;
  final bool isActive;
  final DateTime? createdAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
    required this.isActive,
    this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Informasi Sistem',
      body: json['body']?.toString() ?? '',
      severity: json['severity']?.toString() ?? 'info',
      isActive: json['is_active'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

final activeAnnouncementProvider =
    StateProvider<AnnouncementModel?>((ref) => null);

final dismissedAnnouncementIdProvider = StateProvider<String?>((ref) => null);
