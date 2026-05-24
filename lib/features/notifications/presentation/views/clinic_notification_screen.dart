import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/notification_service.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

// ═══════════════════════════════════════════════════════════════════
// CLINIC NOTIFICATIONS SCREEN
// [Routes.clinicNotifications]
// ═══════════════════════════════════════════════════════════════════

class ClinicNotificationsScreen extends StatefulWidget {
  const ClinicNotificationsScreen({super.key});
  @override
  State<ClinicNotificationsScreen> createState() =>
      _ClinicNotificationsScreenState();
}

class _ClinicNotificationsScreenState
    extends State<ClinicNotificationsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    _load();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    if (_channel != null) {
      Supabase.instance.client.removeChannel(_channel!);
    }
    super.dispose();
  }

  // ── Live Realtime subscription ────────────────────────────
  // When a new notification row is inserted, prepend it to the
  // list immediately — no manual pull-to-refresh needed.
  Future<void> _subscribeRealtime() async {
    final prefs  = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id') ?? '';
    if (userId.isEmpty) return;

    _channel = Supabase.instance.client
        .channel('clinic-notif-screen:$userId')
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
        final row = Map<String, dynamic>.from(payload.newRecord);
        if (mounted) setState(() => _items.insert(0, row));
      },
    )
        .subscribe();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await NotificationService.instance.fetchAll();
      if (mounted) setState(() { _items = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'تعذّر تحميل الإشعارات'; _loading = false; });
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.instance.markAllRead();
    if (mounted) {
      setState(() {
        for (final n in _items) { n['is_read'] = true; }
      });
    }
  }

  // ── Icon & colour — keyed on status_trigger (what backend stores) ──
  (IconData, Color) _iconFor(String? trigger) {
    switch (trigger) {
      case 'confirmed':  return (Icons.check_circle_rounded,   const Color(0xFFD1FAE5));
      case 'pending':    return (Icons.hourglass_top_rounded,  const Color(0xFFFEF3C7));
      case 'cancelled':  return (Icons.cancel_rounded,         const Color(0xFFFFE4E6));
      case 'completed':  return (Icons.task_alt_rounded,       const Color(0xFFDCFCE7));
      case 'waiting':    return (Icons.access_time_filled_rounded, const Color(0xFFEDE9FE));
      default:           return (Icons.notifications_rounded,  AppColors.cLight);
    }
  }

  Color _dotColor(String? trigger) {
    switch (trigger) {
      case 'confirmed':  return const Color(0xFF16A34A);
      case 'pending':    return const Color(0xFFD97706);
      case 'cancelled':  return const Color(0xFFDC2626);
      case 'completed':  return const Color(0xFF15803D);
      case 'waiting':    return const Color(0xFF7C3AED);
      default:           return AppColors.cPrimary;
    }
  }

  String _timeAgo(String? iso) {
    if (iso == null) return '';
    try {
      final dt   = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inSeconds < 60)  return 'الآن';
      if (diff.inMinutes < 60)  return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours   < 24)  return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays    < 7)   return 'منذ ${diff.inDays} يوم';
      return 'منذ ${(diff.inDays / 7).floor()} أسبوع';
    } catch (_) { return ''; }
  }

  // ── Group items into Today / Yesterday / Earlier ──────────
  Map<String, List<Map<String, dynamic>>> _grouped() {
    final today     = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final groups    = <String, List<Map<String, dynamic>>>{
      'اليوم':       [],
      'أمس':         [],
      'سابقاً': [],
    };
    for (final n in _items) {
      try {
        final dt = DateTime.parse(n['created_at'].toString()).toLocal();
        if (dt.year == today.year && dt.month == today.month && dt.day == today.day) {
          groups['اليوم']!.add(n);
        } else if (dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day) {
          groups['أمس']!.add(n);
        } else {
          groups['سابقاً']!.add(n);
        }
      } catch (_) {
        groups['سابقاً']!.add(n);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => n['is_read'] == false).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text(
          unread > 0 ? 'الإشعارات ($unread غير مقروء)' : 'الإشعارات',
          style: AppTextStyles.h4,
        ),
        backgroundColor: AppColors.white,
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text('تحديد الكل مقروء',
                  style: AppTextStyles.label.copyWith(color: AppColors.cPrimary)),
            ),
        ],
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.border)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.cPrimary))
          : _error != null
          ? _ErrorView(message: _error!, onRetry: _load)
          : _items.isEmpty
          ? const _EmptyView()
          : RefreshIndicator(
        onRefresh: _load,
        color: AppColors.cPrimary,
        child: _buildList(),
      ),
    );
  }

  Widget _buildList() {
    final groups  = _grouped();
    final widgets = <Widget>[];

    for (final entry in groups.entries) {
      final label = entry.key;
      final items = entry.value;
      if (items.isEmpty) continue;

      // Section header
      widgets.add(_SectionHeader(label: label));

      for (var i = 0; i < items.length; i++) {
        final n        = items[i];
        final isUnread  = n['is_read'] == false;
        final trigger   = n['status_trigger']?.toString();
        final (icon, bg) = _iconFor(trigger);
        final dot        = _dotColor(trigger);

        widgets.add(_NotifTile(
          title:    n['title']?.toString() ?? '',
          body:     n['body']?.toString()  ?? '',
          timeAgo:  _timeAgo(n['created_at']?.toString()),
          isUnread: isUnread,
          icon:     icon,
          iconBg:   bg,
          dotColor: dot,
          onTap: () async {
            if (isUnread) {
              await NotificationService.instance.markRead(n['id'].toString());
              if (mounted) setState(() => n['is_read'] = true);
            }
          },
        ));

        if (i < items.length - 1) {
          widgets.add(const Divider(height: 1, color: AppColors.border));
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: widgets,
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.bg,
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(
          color: AppColors.textHint,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final String title, body, timeAgo;
  final bool isUnread;
  final IconData icon;
  final Color iconBg, dotColor;
  final VoidCallback onTap;

  const _NotifTile({
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.isUnread,
    required this.icon,
    required this.iconBg,
    required this.dotColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        color: isUnread
            ? AppColors.cLight.withOpacity(0.35)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Icon bubble
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: dotColor, size: 22),
          ),
          const SizedBox(width: 12),
          // Text
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                  )),
              const SizedBox(height: 4),
              Text(body,
                  style: AppTextStyles.bodySm.copyWith(height: 1.5, color: AppColors.textSub)),
              const SizedBox(height: 6),
              Text(timeAgo,
                  style: AppTextStyles.label.copyWith(
                    color: isUnread ? dotColor : AppColors.textHint,
                    fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                  )),
            ]),
          ),
          // Unread dot
          if (isUnread)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 2),
              child: Container(
                width: 8, height: 8,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
            ),
        ]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textHint),
        const SizedBox(height: 12),
        Text(message, style: AppTextStyles.body),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
      ]),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🔔', style: TextStyle(fontSize: 52)),
        const SizedBox(height: 12),
        Text('لا توجد إشعارات بعد',
            style: AppTextStyles.body.copyWith(color: AppColors.textSub)),
        const SizedBox(height: 6),
        Text('ستظهر هنا عند تحديث حالة المواعيد',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textHint)),
      ]),
    );
  }
}