import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';

class GreetingPreset {
  final String id;
  final String label;
  final String text;

  const GreetingPreset({
    required this.id,
    required this.label,
    required this.text,
  });

  factory GreetingPreset.fromJson(Map<String, dynamic> json) {
    return GreetingPreset(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }
}

class MessageJob {
  final String id;
  final String senderScope;
  final String targetNumber;
  final String greetingText;
  final int repeatCount;
  final int delayValue;
  final String delayUnit;
  final int sentCount;
  final String status;
  final DateTime? createdAt;

  const MessageJob({
    required this.id,
    required this.senderScope,
    required this.targetNumber,
    required this.greetingText,
    required this.repeatCount,
    required this.delayValue,
    required this.delayUnit,
    required this.sentCount,
    required this.status,
    this.createdAt,
  });

  String get delayLabel =>
      '$delayValue ${delayUnit == 'minutes' ? 'menit' : 'detik'}';

  factory MessageJob.fromJson(Map<String, dynamic> json) {
    return MessageJob(
      id: json['id']?.toString() ?? '',
      senderScope: json['sender_scope']?.toString() ?? 'personal',
      targetNumber: json['target_number']?.toString() ?? '',
      greetingText: json['greeting_text']?.toString() ?? '',
      repeatCount: int.tryParse('${json['repeat_count']}') ?? 1,
      delayValue: int.tryParse('${json['delay_value']}') ?? 1,
      delayUnit: json['delay_unit']?.toString() ?? 'seconds',
      sentCount: int.tryParse('${json['sent_count']}') ?? 0,
      status: json['status']?.toString() ?? 'queued',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class ComposerRepository {
  final Dio _dio;

  ComposerRepository(this._dio);

  Future<List<GreetingPreset>> getPresets() async {
    final res = await _dio.get('/api/messages/presets');
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['presets'] as List? ?? [])
        .map((e) => GreetingPreset.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<MessageJob>> getHistory() async {
    final res = await _dio.get('/api/messages/history');
    final data = Map<String, dynamic>.from(res.data as Map);
    return (data['history'] as List? ?? [])
        .map((e) => MessageJob.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> sendGreeting({
    required String senderId,
    required String targetNumber,
    String? greetingPreset,
    required String greetingText,
    required int repeatCount,
    required int delayValue,
    required String delayUnit,
  }) async {
    await _dio.post(
      '/api/messages/send',
      data: {
        'sender_id': senderId,
        'target_number': targetNumber,
        'greeting_preset': greetingPreset,
        'greeting_text': greetingText,
        'repeat_count': repeatCount,
        'delay_value': delayValue,
        'delay_unit': delayUnit,
      },
    );
  }
}

final composerRepositoryProvider = Provider<ComposerRepository>((ref) {
  return ComposerRepository(ref.watch(dioClientProvider).dio);
});

final greetingPresetsProvider = FutureProvider<List<GreetingPreset>>((ref) {
  return ref.watch(composerRepositoryProvider).getPresets();
});

final messageHistoryProvider = FutureProvider<List<MessageJob>>((ref) {
  return ref.watch(composerRepositoryProvider).getHistory();
});
