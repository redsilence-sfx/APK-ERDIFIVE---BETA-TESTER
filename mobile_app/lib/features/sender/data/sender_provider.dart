import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';

class WaSender {
  final String id;
  final String? ownerUserId;
  final String scope;
  final String sessionId;
  final String label;
  final String phoneNumber;
  final String status;
  final String? lastPairingCode;
  final String? lastDisconnectReason;

  const WaSender({
    required this.id,
    this.ownerUserId,
    required this.scope,
    required this.sessionId,
    required this.label,
    required this.phoneNumber,
    required this.status,
    this.lastPairingCode,
    this.lastDisconnectReason,
  });

  bool get isConnected => status == 'connected';
  bool get isReconnecting => status == 'reconnecting';

  String get scopeLabel {
    switch (scope) {
      case 'global':
        return 'Global';
      case 'owner_only':
        return 'Owner Only';
      default:
        return 'Pribadi';
    }
  }

  factory WaSender.fromJson(Map<String, dynamic> json) {
    return WaSender(
      id: json['id']?.toString() ?? '',
      ownerUserId: json['owner_user_id']?.toString(),
      scope: json['scope']?.toString() ?? 'personal',
      sessionId: json['session_id']?.toString() ?? '',
      label: json['label']?.toString() ?? 'Sender',
      phoneNumber: json['phone_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'disconnected',
      lastPairingCode: json['last_pairing_code']?.toString(),
      lastDisconnectReason: json['last_disconnect_reason']?.toString(),
    );
  }
}

class PairingResult {
  final WaSender sender;
  final String? pairingCode;
  final String? qr;

  const PairingResult({
    required this.sender,
    this.pairingCode,
    this.qr,
  });
}

class SenderRepository {
  final Dio _dio;

  SenderRepository(this._dio);

  Future<List<WaSender>> listSenders() async {
    final res = await _dio.get('/api/senders');
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['senders'] as List? ?? [])
        .map((e) => WaSender.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<PairingResult> pairSender({
    required String phoneNumber,
    required String label,
    required String scope,
  }) async {
    final res = await _dio.post(
      '/api/senders/pair',
      data: {
        'phone_number': phoneNumber,
        'label': label,
        'scope': scope,
      },
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    return PairingResult(
      sender: WaSender.fromJson(Map<String, dynamic>.from(data['sender'] as Map)),
      pairingCode: data['pairing_code']?.toString(),
      qr: data['qr']?.toString(),
    );
  }

  Future<void> deleteSender(String id) async {
    await _dio.delete('/api/senders/$id');
  }
}

final senderRepositoryProvider = Provider<SenderRepository>((ref) {
  return SenderRepository(ref.watch(dioClientProvider).dio);
});

final sendersProvider = FutureProvider<List<WaSender>>((ref) async {
  final rt = ref.read(authRealtimeServiceProvider);
  rt.subscribeSenders(onChanged: () {
    ref.invalidateSelf();
  });
  return ref.watch(senderRepositoryProvider).listSenders();
});
