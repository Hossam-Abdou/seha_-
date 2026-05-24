import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  RealtimeChannel? _channel;

  // ── Guards ────────────────────────────────────────────────
  bool _isSigningIn    = false; // prevents concurrent sign-in calls
  bool _isSubscribing  = false; // prevents concurrent subscribe calls
  bool _supabaseReady  = false; // true once signInWithPassword succeeded

  static const _channelId   = 'mawaeedi_channel';
  static const _channelName = 'مواعيدي';
  static const _channelDesc = 'إشعارات المواعيد الطبية';

  SupabaseClient get _client => Supabase.instance.client;

  // ══════════════════════════════════════════════════════════
  // SIGN INTO SUPABASE — called once, result cached
  // Never calls signOut() anywhere — that's what caused the loop.
  // ══════════════════════════════════════════════════════════
  Future<bool> _ensureSupabaseSession() async {
    // Already have a live session — nothing to do
    if (_supabaseReady && _client.auth.currentSession != null) return true;

    // Prevent two coroutines signing in simultaneously
    if (_isSigningIn) {
      // Wait up to 5 seconds for the in-progress sign-in
      for (var i = 0; i < 50; i++) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!_isSigningIn) break;
      }
      return _supabaseReady;
    }

    _isSigningIn = true;
    try {
      final prefs    = await SharedPreferences.getInstance();
      final phone    = prefs.getString('phone')    ?? '';
      final code     = prefs.getString('code')     ?? '965';
      final password = prefs.getString('password') ?? '';
      final role     = prefs.getString('role')     ?? 'patient';

      if (phone.isEmpty || password.isEmpty) {
        debugPrint('⚠️ NotificationService: phone/password not saved yet');
        return false;
      }

      final prefix    = role == 'clinic' ? 'clinic' : 'patient';
      final digits    = code.replaceAll(RegExp(r'\D'), '') +
                        phone.replaceAll(RegExp(r'\D'), '');
      final email     = '$prefix.$digits@mawaeedi.app';

      debugPrint('🔑 NotificationService: signing into Supabase as $email');

      final res = await _client.auth.signInWithPassword(
        email: email, password: password,
      );

      _supabaseReady = res.session != null;
      debugPrint(_supabaseReady
          ? '✅ NotificationService: Supabase session ready'
          : '❌ NotificationService: sign-in returned no session');
      return _supabaseReady;
    } catch (e) {
      debugPrint('❌ NotificationService: _ensureSupabaseSession error: $e');
      return false;
    } finally {
      _isSigningIn = false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // INIT — call once in main()
  // ══════════════════════════════════════════════════════════
  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onTap,
    );

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId, _channelName,
          description:     _channelDesc,
          importance:      Importance.max,
          playSound:       true,
          enableVibration: true,
        ),
      );
      await androidImpl.requestNotificationsPermission();
    }
  }

  // ══════════════════════════════════════════════════════════
  // START LISTENING — call after login (and on app start for returning users)
  // ══════════════════════════════════════════════════════════
  Future<void> startListening() async {
    // Prevent concurrent calls from racing each other
    if (_isSubscribing) return;
    _isSubscribing = true;

    try {
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '';
      if (userId.isEmpty) {
        debugPrint('⚠️ NotificationService: no user_id — skipping');
        return;
      }

      // Already subscribed for this user — nothing to do
      if (_channel != null) {
        debugPrint('ℹ️ NotificationService: channel already active');
        return;
      }

      final ok = await _ensureSupabaseSession();
      if (!ok) {
        debugPrint('⚠️ NotificationService: no Supabase session — skipping Realtime');
        return;
      }

      debugPrint('🔔 NotificationService: subscribing for user $userId');

      _channel = _client
          .channel('notif:$userId')
          .onPostgresChanges(
            event:  PostgresChangeEvent.insert,
            schema: 'public',
            table:  'notifications',
            filter: PostgresChangeFilter(
              type:   PostgresChangeFilterType.eq,
              column: 'user_id',
              value:  userId,
            ),
            callback: (payload) {
              final row   = payload.newRecord;
              final title = row['title']?.toString()         ?? 'مواعيدي';
              final body  = row['body']?.toString()          ?? '';
              final type  = row['status_trigger']?.toString();
              debugPrint('🔔 New notification: $title');
              _show(title: title, body: body, type: type);
            },
          )
          .subscribe((status, [err]) {
            debugPrint('🔔 Channel status: $status | err: $err');
            // Do NOT call startListening() here — that caused the infinite loop.
            // The channel will reconnect automatically if the connection drops.
          });
    } finally {
      _isSubscribing = false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // STOP LISTENING — call on logout ONLY
  // IMPORTANT: do NOT call auth.signOut() here — that fired
  //            an auth state change that triggered the loop.
  // ══════════════════════════════════════════════════════════
  Future<void> stopListening() async {
    if (_channel != null) {
      await _client.removeChannel(_channel!);
      _channel = null;
      debugPrint('🔕 NotificationService: channel removed');
    }
    // Reset session state so next login re-authenticates cleanly
    _supabaseReady = false;
  }

  // ══════════════════════════════════════════════════════════
  // FETCH ALL
  // ══════════════════════════════════════════════════════════
  Future<List<Map<String, dynamic>>> fetchAll() async {
    try {
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '';
      if (userId.isEmpty) return [];

      await _ensureSupabaseSession();

      final data = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      debugPrint('🔔 fetchAll: ${(data as List).length} notifications');
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('❌ fetchAll error: $e');
      return [];
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _ensureSupabaseSession();
      await _client.from('notifications')
          .update({'is_read': true}).eq('id', id);
    } catch (e) {
      debugPrint('❌ markRead error: $e');
    }
  }

  Future<void> markAllRead() async {
    try {
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '';
      if (userId.isEmpty) return;
      await _ensureSupabaseSession();
      await _client.from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      debugPrint('❌ markAllRead error: $e');
    }
  }

  Future<int> unreadCount() async {
    try {
      final prefs  = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '';
      if (userId.isEmpty) return 0;
      await _ensureSupabaseSession();
      final data = await _client.from('notifications')
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);
      return (data as List).length;
    } catch (_) { return 0; }
  }

  // ══════════════════════════════════════════════════════════
  // SHOW LOCAL NOTIFICATION
  // ══════════════════════════════════════════════════════════
  Future<void> _show({
    required String title,
    required String body,
    String? type,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _plugin.show(
      id, title, body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId, _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority:   Priority.high,
          playSound:  true,
          color:      _colorForType(type),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: type,
    );
  }

  void _onTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Color? _colorForType(String? type) {
    switch (type) {
      case 'confirmed': return const Color(0xFF0D6E6E);
      case 'cancelled': return const Color(0xFFDC2626);
      case 'completed': return const Color(0xFF16A34A);
      case 'waiting':   return const Color(0xFF7C3AED);
      case 'pending':   return const Color(0xFFD97706);
      default:          return null;
    }
  }
}