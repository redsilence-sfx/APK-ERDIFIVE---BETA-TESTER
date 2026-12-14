import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static const String _deviceIdKey = 'erdifive_device_id';
  static const String _tokenKey = 'erdifive_jwt_token';

  final FlutterSecureStorage _storage;
  final Uuid _uuid;
  String? _cachedDeviceId;

  DeviceIdService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        _uuid = const Uuid();

  Future<String> getOrCreateDeviceId() async {
    if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
      return _cachedDeviceId!;
    }
    var existing = await _storage.read(key: _deviceIdKey);
    if (existing == null || existing.trim().isEmpty) {
      existing = _uuid.v4();
      await _storage.write(key: _deviceIdKey, value: existing);
    }
    _cachedDeviceId = existing;
    return existing;
  }

  String getDeviceName() {
    if (kIsWeb) return 'Web Browser';
    return defaultTargetPlatform.name;
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);
}
