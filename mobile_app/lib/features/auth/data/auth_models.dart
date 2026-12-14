class UserProfile {
  final String id;
  final String username;
  final String role;
  final String? packageType;
  final String accountStatus;
  final String? boundDeviceId;
  final String? boundDeviceName;
  final int tokenVersion;
  final DateTime? expiredAt;
  final int? remainingSeconds;

  const UserProfile({
    required this.id,
    required this.username,
    required this.role,
    this.packageType,
    required this.accountStatus,
    this.boundDeviceId,
    this.boundDeviceName,
    required this.tokenVersion,
    this.expiredAt,
    this.remainingSeconds,
  });

  bool get isOwner => role == 'owner';

  String get remainingLabel {
    if (isOwner || remainingSeconds == null) return 'Lifetime';
    final secs = remainingSeconds!;
    if (secs <= 0) return 'Habis';
    final days = secs ~/ 86400;
    if (days >= 1) return '$days Hari';
    final hours = secs ~/ 3600;
    if (hours >= 1) return '$hours Jam';
    final mins = (secs ~/ 60).clamp(1, 59);
    return '$mins Menit';
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      role: json['role']?.toString() ?? 'buyer',
      packageType: json['package_type']?.toString(),
      accountStatus: json['account_status']?.toString() ?? 'active',
      boundDeviceId: json['bound_device_id']?.toString(),
      boundDeviceName: json['bound_device_name']?.toString(),
      tokenVersion: int.tryParse('${json['token_version']}') ?? 1,
      expiredAt: json['expired_at'] != null
          ? DateTime.tryParse(json['expired_at'].toString())
          : null,
      remainingSeconds: json['remaining_seconds'] != null
          ? int.tryParse('${json['remaining_seconds']}')
          : null,
    );
  }
}
