import 'package:dio/dio.dart';
import 'auth_models.dart';

class LoginResult {
  final String token;
  final UserProfile user;

  const LoginResult({required this.token, required this.user});
}

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<LoginResult> login({
    required String username,
    required String password,
  }) async {
    final res = await _dio.post(
      '/api/auth/login',
      data: {'username': username, 'password': password},
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    return LoginResult(
      token: data['token'].toString(),
      user: UserProfile.fromJson(Map<String, dynamic>.from(data['user'] as Map)),
    );
  }

  Future<UserProfile> me() async {
    final res = await _dio.get('/api/auth/me');
    final data = Map<String, dynamic>.from(res.data as Map);
    return UserProfile.fromJson(Map<String, dynamic>.from(data['user'] as Map));
  }

  Future<void> logout() async {
    await _dio.post('/api/auth/logout');
  }

  Future<Map<String, dynamic>?> fetchActiveAnnouncement() async {
    final res = await _dio.get('/api/announcements/active');
    final data = Map<String, dynamic>.from(res.data as Map);
    if (data['announcement'] is Map) {
      return Map<String, dynamic>.from(data['announcement'] as Map);
    }
    return null;
  }
}
