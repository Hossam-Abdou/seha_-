import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

// ═══════════════════════════════════════════════════════════════════
// CLINIC REPORTS  [Routes.clinicReports]
// ═══════════════════════════════════════════════════════════════════

class ClinicReportsScreen extends StatefulWidget {
  const ClinicReportsScreen({super.key});
  @override
  State<ClinicReportsScreen> createState() => _ClinicReportsScreenState();
}

class _ClinicReportsScreenState extends State<ClinicReportsScreen> {
  int _period = 0;
  final _periods = ['هذا الأسبوع', 'هذا الشهر', '3 أشهر', 'هذا العام'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.cPrimary, AppColors.cAccent]),
            ),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                GhostBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(width: 12),
                Text('التقارير والإحصائيات', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              ]),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: List.generate(_periods.length, (i) {
                  final isActive = _period == i;
                  return GestureDetector(
                    onTap: () => setState(() => _period = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: EdgeInsets.only(left: i < _periods.length - 1 ? 8 : 0),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.white : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: isActive ? Colors.white : Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(_periods[i], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? AppColors.cPrimary : Colors.white)),
                    ),
                  );
                })),
              ),
            ]),
          ),
        ),

        // Stats grid
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Column(children: [
              Row(children: [
                _ReportCard('147', 'إجمالي المواعيد',   AppColors.cPrimary, Assets.iconsPatientNavAppointments),
                const SizedBox(width: 12),
                _ReportCard('132', 'مواعيد مكتملة',    AppColors.green,    Assets.iconsCheckmarkDone),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _ReportCard('12',  'إلغاءات',            AppColors.red,      Assets.iconsBusyUnavailable),
                const SizedBox(width: 12),
                _ReportCard('735', 'الإيراد (د.ك)',       AppColors.amber,    Assets.iconsPriceMoney),
              ]),
              const SizedBox(height: 16),

              // Top doctors
              AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('أداء الأطباء', style: AppTextStyles.label),
                const SizedBox(height: 14),
                ...[
                  (Assets.iconsDoctorMale,   'د. سالم العتيبي',  'أسنان تجميلية', 58, 0.82),
                  (Assets.iconsDoctorFemale, 'د. نورة المطيري', 'تقويم',           47, 0.67),
                  (Assets.iconsDoctorMale,   'د. فهد الرشيدي',  'جراحة فم',        42, 0.60),
                ].map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(children: [
                    Row(children: [
                      Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.cLight, shape: BoxShape.circle),
                        child: Center(child: Image.asset(d.$1, width: 20, height: 20))),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(d.$2, style: AppTextStyles.bodyMd),
                        Text(d.$3, style: AppTextStyles.caption),
                      ])),
                      Text('${d.$4} موعد', style: AppTextStyles.bodyMd.copyWith(color: AppColors.cPrimary)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(value: d.$5, minHeight: 6, backgroundColor: AppColors.cLight, valueColor: const AlwaysStoppedAnimation<Color>(AppColors.cPrimary)),
                    ),
                  ]),
                )),
              ])),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String number, label;
  final Color color;
  final String iconPath;
  const _ReportCard(this.number, this.label, this.color, this.iconPath);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Center(child: Image.asset(iconPath, width: 20, height: 20))),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(number, style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: AppTextStyles.label.copyWith(fontSize: 10)),
        ]),
      ]),
    ));
  }
}

// ═══════════════════════════════════════════════════════════════════
// CLINIC WORKING HOURS  [Routes.clinicHours]
// ═══════════════════════════════════════════════════════════════════

class ClinicHoursScreen extends StatelessWidget {
  const ClinicHoursScreen({super.key});

  static const _days = [
    ('الأحد',    true,  '9:00 ص – 1:00 م | 4:00 م – 8:00 م'),
    ('الاثنين',  true,  '9:00 ص – 1:00 م | 4:00 م – 8:00 م'),
    ('الثلاثاء', true,  '9:00 ص – 1:00 م | 4:00 م – 8:00 م'),
    ('الأربعاء', true,  '9:00 ص – 1:00 م'),
    ('الخميس',   true,  '9:00 ص – 1:00 م'),
    ('الجمعة',   false, 'إجازة'),
    ('السبت',    false, 'إجازة'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Column(children: [
          Text('ساعات العمل', style: AppTextStyles.h4),
          Text('ضبط جدول عمل العيادة', style: AppTextStyles.caption),
        ]),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
        backgroundColor: AppColors.white,
      ),
      body: Column(children: [
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _days.length,
          itemBuilder: (_, i) {
            final (name, isWork, shift) = _days[i];
            return _DayRow(name: name, isWork: isWork, shift: shift);
          },
        )),
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(label: '💾 حفظ الإعدادات', bg: AppColors.cPrimary),
        ),
      ]),
    );
  }
}

class _DayRow extends StatefulWidget {
  final String name, shift;
  final bool isWork;
  const _DayRow({required this.name, required this.isWork, required this.shift});
  @override
  State<_DayRow> createState() => _DayRowState();
}

class _DayRowState extends State<_DayRow> {
  late bool _on;
  @override
  void initState() { super.initState(); _on = widget.isWork; }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        SizedBox(
          width: 64,
          child: Text(widget.name, style: AppTextStyles.bodyMd.copyWith(color: _on ? AppColors.text : AppColors.textHint)),
        ),
        Expanded(child: Text(widget.shift, style: AppTextStyles.caption.copyWith(color: _on ? AppColors.textSub : AppColors.textHint))),
        GestureDetector(
          onTap: () => setState(() => _on = !_on),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 24,
            decoration: BoxDecoration(color: _on ? AppColors.cPrimary : AppColors.border, borderRadius: BorderRadius.circular(12)),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: _on ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(margin: const EdgeInsets.all(3), width: 18, height: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ADD DOCTOR  [Routes.clinicAddDoctor]
// ═══════════════════════════════════════════════════════════════════

class ClinicAddDoctorScreen extends StatelessWidget {
  const ClinicAddDoctorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Column(children: [
          Text('إضافة طبيب', style: AppTextStyles.h4),
          Text('أضف طبيباً جديداً للعيادة', style: AppTextStyles.caption),
        ]),
        backgroundColor: AppColors.white,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Avatar selector
          Center(child: Stack(children: [
            Container(
              width: 84, height: 84,
              decoration: BoxDecoration(color: AppColors.cLight, shape: BoxShape.circle),
              child: Center(
                child: Image.asset(Assets.iconsDoctorMale, width: 44, height: 44),
              ),
            ),
            Positioned(bottom: 0, left: 0,
              child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: AppColors.cPrimary, shape: BoxShape.circle),
                child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white))),
          ])),
          const SizedBox(height: 24),

          AppCard(padding: const EdgeInsets.all(18), child: Column(children: [
            _DocField('الاسم الكامل',     'د. اسم الطبيب'),
            const Divider(height: 1, color: AppColors.border),
            _DocField('التخصص',          'أسنان / قلب / عيون...'),
            const Divider(height: 1, color: AppColors.border),
            _DocField('رقم الترخيص',    'رقم الترخيص الطبي'),
            const Divider(height: 1, color: AppColors.border),
            _DocField('رقم الجوال',     '+965 XXXX XXXX'),
            const Divider(height: 1, color: AppColors.border),
            _DocField('البريد الإلكتروني','doctor@example.com'),
          ])),
          const SizedBox(height: 20),
          AppButton(label: '+ إضافة الطبيب', bg: AppColors.cPrimary,
            onTap: () => Navigator.pop(context)),
        ]),
      ),
    );
  }
}

class _DocField extends StatelessWidget {
  final String label, hint;
  const _DocField(this.label, this.hint);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 6),
        TextFormField(
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          decoration: InputDecoration(hintText: hint),
          style: AppTextStyles.body.copyWith(fontSize: 15),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// CLINIC NOTIFICATIONS  [Routes.clinicNotifications]
// ═══════════════════════════════════════════════════════════════════

class ClinicNotificationsScreen extends StatelessWidget {
  const ClinicNotificationsScreen({super.key});

  static const _notifs = [
    _ClinicNotif(Assets.iconsPatientNavAppointments, AppColors.cLight,    'حجز جديد',            'أحمد الكندري حجز موعد الأحد 6 أبريل • 10:00 ص',    '5 دقائق', true),
    _ClinicNotif(Assets.iconsBusyUnavailable,         AppColors.redLight,  'إلغاء موعد',          'خالد البدر ألغى موعده المقرر غداً الساعة 4:00 م',  'ساعة',    true),
    _ClinicNotif(Assets.iconsPriceMoney,              AppColors.greenLight,'دفع مستلم',            'استلام 5.000 د.ك من فاطمة العنزي عبر KNET',         'أمس',     false),
    _ClinicNotif(Assets.iconsStatsChart,              AppColors.amberLight,'تقرير أسبوعي',        'تقرير هذا الأسبوع جاهز: 28 موعداً • 140 د.ك',        'يومان',   false),
    _ClinicNotif(Assets.iconsPremiumDiamond,          AppColors.amberLight,'تجديد الاشتراك',     'يتجدد اشتراكك في 1 مايو 2026 — يوم آخر',             '3 أيام',  false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text('الإشعارات', style: AppTextStyles.h4),
        backgroundColor: AppColors.white,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifs.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
        itemBuilder: (_, i) {
          final n = _notifs[i];
          return Container(
            color: n.isUnread ? AppColors.cLight.withOpacity(0.4) : Colors.transparent,
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: n.iconBg, borderRadius: BorderRadius.circular(14)),
                child: Center(child: Image.asset(n.iconPath, width: 20, height: 20))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(n.title, style: AppTextStyles.bodyMd),
                const SizedBox(height: 4),
                Text(n.body, style: AppTextStyles.bodySm.copyWith(height: 1.5)),
                const SizedBox(height: 6),
                Text(n.time, style: AppTextStyles.label.copyWith(color: n.isUnread ? AppColors.cPrimary : AppColors.textHint)),
              ])),
              if (n.isUnread)
                Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 4), decoration: const BoxDecoration(color: AppColors.cPrimary, shape: BoxShape.circle)),
            ]),
          );
        },
      ),
    );
  }
}

class _ClinicNotif {
  final String iconPath, title, body, time;
  final Color iconBg;
  final bool isUnread;
  const _ClinicNotif(this.iconPath, this.iconBg, this.title, this.body, this.time, this.isUnread);
}
