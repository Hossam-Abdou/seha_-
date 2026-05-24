import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notification_service.dart';
import '../../generated/assets.dart';

/// Drop-in bell icon with a live red badge showing unread count.
/// Listens to Supabase Realtime inserts — badge updates instantly
/// when a new notification arrives without any manual refresh.
///
/// Usage (in any header/AppBar):
///   NotificationBell(route: Routes.clinicNotifications, color: AppColors.cPrimary)
///   NotificationBell(route: Routes.patientNotifications, color: AppColors.pPrimary)
class NotificationBell extends StatefulWidget {
  final String route;
  final Color primaryColor;
  final Color? iconColor; // defaults to white

  const NotificationBell({
    super.key,
    required this.route,
    required this.primaryColor,
    this.iconColor,
  });

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _unread = 0;
  RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    _loadCount();
    _subscribe();
  }

  @override
  void dispose() {
    if (_channel != null) {
      Supabase.instance.client.removeChannel(_channel!);
    }
    super.dispose();
  }

  Future<void> _loadCount() async {
    final count = await NotificationService.instance.unreadCount();
    if (mounted) setState(() => _unread = count);
  }

  Future<void> _subscribe() async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id') ?? '';
    if (userId.isEmpty) return;

    // Re-use the already-authenticated Supabase client from NotificationService
    _channel = Supabase.instance.client
        .channel('bell:$userId')
        .onPostgresChanges(
      event:  PostgresChangeEvent.insert,
      schema: 'public',
      table:  'notifications',
      filter: PostgresChangeFilter(
        type:   PostgresChangeFilterType.eq,
        column: 'user_id',
        value:  userId,
      ),
      callback: (_) {
        // A new notification arrived — increment badge instantly
        if (mounted) setState(() => _unread++);
      },
    )
        .subscribe();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.pushNamed(context, widget.route);
        // Refresh count after returning from the notifications screen
        _loadCount();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3), width: 1.5,
              ),
            ),
            child: Center(
              child: Image.asset(
                Assets.iconsNotificationBell,
                width: 20, height: 20,
                color: widget.iconColor ?? Colors.white,
              ),
            ),
          ),
          if (_unread > 0)
            Positioned(
              top: -2, right: -2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  shape: _unread < 10 ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: _unread >= 10
                      ? BorderRadius.circular(8)
                      : null,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  _unread > 99 ? '99+' : '$_unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}