import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/providers/core_providers.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

class AuthState {
  final bool initialized;
  final bool loading;
  final UserProfile? user;
  final String? errorMessage;
  final String? forceLogoutReason;

  const AuthState({
    this.initialized = false,
    this.loading = false,
    this.user,
    this.errorMessage,
    this.forceLogoutReason,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    bool? initialized,
    bool? loading,
    UserProfile? user,
    bool clearUser = false,
    String? errorMessage,
    bool clearError = false,
    String? forceLogoutReason,
    bool clearForceLogout = false,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      loading: loading ?? this.loading,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      forceLogoutReason: clearForceLogout
          ? null
          : (forceLogoutReason ?? this.forceLogoutReason),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioClientProvider).dio);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AuthState()) {
    _ref.read(authInterceptorProvider).onForceLogout = forceLogout;
    restoreSession();
  }

  Future<void> restoreSession() async {
    final deviceService = _ref.read(deviceIdServiceProvider);
    final token = await deviceService.readToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(initialized: true, clearUser: true);
      return;
    }

    try {
      final user = await _ref.read(authRepositoryProvider).me();
      state = state.copyWith(
        initialized: true,
        user: user,
        clearError: true,
      );
      _attachRealtime(user);
      await _syncAnnouncement();
    } catch (_) {
      await deviceService.clearToken();
      state = state.copyWith(initialized: true, clearUser: true);
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    state = state.copyWith(
      loading: true,
      clearError: true,
      clearForceLogout: true,
    );
    try {
      final res = await _ref
          .read(authRepositoryProvider)
          .login(username: username, password: password);
      await _ref.read(deviceIdServiceProvider).saveToken(res.token);
      state = state.copyWith(
        initialized: true,
        loading: false,
        user: res.user,
        clearError: true,
      );
      _attachRealtime(res.user);
      await _syncAnnouncement();
      return true;
    } catch (err) {
      state = state.copyWith(
        loading: false,
        errorMessage: extractApiError(err, 'Login gagal. Periksa kredensial Anda.'),
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Clear local session even if backend unreachable.
    }
    _ref.read(authRealtimeServiceProvider).disposeAll();
    await _ref.read(deviceIdServiceProvider).clearToken();
    _ref.read(activeAnnouncementProvider.notifier).state = null;
    state = state.copyWith(clearUser: true, clearError: true);
  }

  Future<void> forceLogout(String reason) async {
    if (!state.isAuthenticated) return;
    _ref.read(authRealtimeServiceProvider).disposeAll();
    await _ref.read(deviceIdServiceProvider).clearToken();
    _ref.read(activeAnnouncementProvider.notifier).state = null;
    state = state.copyWith(
      clearUser: true,
      forceLogoutReason: reason,
    );
  }

  void clearForceLogoutReason() {
    state = state.copyWith(clearForceLogout: true);
  }

  void _attachRealtime(UserProfile user) {
    final rt = _ref.read(authRealtimeServiceProvider);
    rt.subscribeUser(
      userId: user.id,
      currentTokenVersion: user.tokenVersion,
      onForceLogout: forceLogout,
    );
    rt.subscribeAnnouncements(
      onChanged: (map) {
        if (map == null) {
          _ref.read(activeAnnouncementProvider.notifier).state = null;
        } else {
          final model = AnnouncementModel.fromJson(map);
          _ref.read(dismissedAnnouncementIdProvider.notifier).state = null;
          _ref.read(activeAnnouncementProvider.notifier).state = model;
        }
      },
    );
  }

  Future<void> _syncAnnouncement() async {
    try {
      final raw = await _ref.read(authRepositoryProvider).fetchActiveAnnouncement();
      if (raw != null) {
        _ref.read(activeAnnouncementProvider.notifier).state =
            AnnouncementModel.fromJson(raw);
      }
    } catch (_) {
      // Non-fatal.
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
