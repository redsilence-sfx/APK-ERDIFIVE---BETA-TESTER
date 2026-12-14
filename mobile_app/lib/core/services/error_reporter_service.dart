import 'package:dio/dio.dart';

class ErrorReporterService {
  final Dio _dio;
  DateTime? _lastSentAt;

  ErrorReporterService(this._dio);

  Future<void> report({
    required String code,
    required String message,
  }) async {
    final now = DateTime.now();
    if (_lastSentAt != null &&
        now.difference(_lastSentAt!) < const Duration(seconds: 30)) {
      return;
    }
    _lastSentAt = now;
    try {
      await _dio.post(
        '/api/errors/report',
        data: {
          'error_code': code,
          'technical_message': message,
        },
      );
    } catch (_) {
      // Avoid recursive error loops if reporting itself fails.
    }
  }
}
