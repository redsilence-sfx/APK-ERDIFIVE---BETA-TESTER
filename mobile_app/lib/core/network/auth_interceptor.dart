import 'package:dio/dio.dart';
import '../services/device_id_service.dart';

typedef ForceLogoutCallback = void Function(String reason);

class AuthInterceptor extends Interceptor {
  static const Set<String> _forceLogoutCodes = {
    'ERR_ACCOUNT_EXPIRED',
    'ERR_SESSION_REVOKED',
    'ERR_ACCOUNT_BLACKLISTED',
    'ERR_DEVICE_BLACKLISTED',
    'ERR_DEVICE_MISMATCH',
  };

  final DeviceIdService _deviceIdService;
  ForceLogoutCallback? onForceLogout;

  AuthInterceptor(this._deviceIdService, {this.onForceLogout});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final deviceId = await _deviceIdService.getOrCreateDeviceId();
    options.headers['X-Device-Id'] = deviceId;
    options.headers['X-Device-Name'] = _deviceIdService.getDeviceName();

    final token = await _deviceIdService.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final data = err.response?.data;
    if (data is Map<String, dynamic>) {
      final code = data['code']?.toString() ?? '';
      final message = data['message']?.toString() ?? 'Sesi berakhir.';
      final isLoginCall = err.requestOptions.path.contains('/api/auth/login');
      if (!isLoginCall && _forceLogoutCodes.contains(code)) {
        onForceLogout?.call(message);
      }
    }
    handler.next(err);
  }
}
