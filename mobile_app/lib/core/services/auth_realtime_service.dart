import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env_config.dart';

class AuthRealtimeService {
  RealtimeChannel? _userChannel;
  RealtimeChannel? _announcementsChannel;
  RealtimeChannel? _sendersChannel;

  void subscribeUser({
    required String userId,
    required int currentTokenVersion,
    required void Function(String reason) onForceLogout,
  }) {
    if (!EnvConfig.hasSupabase) return;
    unsubscribeUser();

    final client = Supabase.instance.client;
    _userChannel = client
        .channel('user-watch-$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: userId,
          ),
          callback: (payload) {
            final record = payload.newRecord;
            final status = record['account_status']?.toString();
            final newTv = int.tryParse('${record['token_version']}');

            if (status == 'blacklisted') {
              onForceLogout('Akun Anda diblokir permanen. Hubungi Owner.');
            } else if (status == 'expired') {
              onForceLogout('Masa aktif paket Anda telah berakhir.');
            } else if (newTv != null && newTv > currentTokenVersion) {
              onForceLogout('Sesi Anda dicabut. Silakan login kembali.');
            }
          },
        )
        .subscribe();
  }

  void subscribeAnnouncements({
    required void Function(Map<String, dynamic>? announcement) onChanged,
  }) {
    if (!EnvConfig.hasSupabase) return;
    unsubscribeAnnouncements();

    final client = Supabase.instance.client;
    _announcementsChannel = client
        .channel('announcements-watch')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'announcements',
          callback: (payload) {
            final record = payload.newRecord;
            if (record.isNotEmpty && record['is_active'] == true) {
              onChanged(Map<String, dynamic>.from(record));
            } else {
              onChanged(null);
            }
          },
        )
        .subscribe();
  }

  void subscribeSenders({required void Function() onChanged}) {
    if (!EnvConfig.hasSupabase) return;
    unsubscribeSenders();

    final client = Supabase.instance.client;
    _sendersChannel = client
        .channel('wa-senders-watch')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'wa_senders',
          callback: (_) => onChanged(),
        )
        .subscribe();
  }

  void unsubscribeUser() {
    if (_userChannel != null) {
      Supabase.instance.client.removeChannel(_userChannel!);
      _userChannel = null;
    }
  }

  void unsubscribeAnnouncements() {
    if (_announcementsChannel != null) {
      Supabase.instance.client.removeChannel(_announcementsChannel!);
      _announcementsChannel = null;
    }
  }

  void unsubscribeSenders() {
    if (_sendersChannel != null) {
      Supabase.instance.client.removeChannel(_sendersChannel!);
      _sendersChannel = null;
    }
  }

  void disposeAll() {
    unsubscribeUser();
    unsubscribeAnnouncements();
    unsubscribeSenders();
  }
}
