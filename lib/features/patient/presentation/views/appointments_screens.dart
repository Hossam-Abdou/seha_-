import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

// ═══════════════════════════════════════════════════════════════════
// MY APPOINTMENTS SCREEN  (tab in bottom nav)
// ═══════════════════════════════════════════════════════════════════

class PatientAppointmentsScreen extends StatefulWidget {
  const PatientAppointmentsScreen({super.key});
  @override
  State<PatientAppointmentsScreen> createState() => _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState extends State<PatientAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(children: [
        // ── Header ──────────────────────────────────────
        Container(
          color: AppColors.white,
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, right: 20, left: 20, bottom: 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مواعيدي', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w800)),
            Text('إدارة حجوزاتك الطبية', style: AppTextStyles.bodySm),
            const SizedBox(height: 12),
            TabBar(
              controller: _tab,
              labelColor: AppColors.pPrimary,
              unselectedLabelColor: AppColors.textSub,
              indicatorColor: AppColors.pPrimary,
              indicatorWeight: 2.5,
              labelStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w500),
              tabs: const [Tab(text: 'القادمة (2)'), Tab(text: 'السابقة'), Tab(text: 'الملغاة')],
            ),
          ]),
        ),
        Expanded(child: TabBarView(controller: _tab, children: [
          _AppointmentsList(onTap: (id) => Navigator.pushNamed(context, Routes.appointmentDetails, arguments: id)),
          const Center(child: Text('لا توجد مواعيد سابقة', style: TextStyle(color: AppColors.textHint, fontFamily: 'Cairo'))),
          const Center(child: Text('لا توجد مواعيد ملغاة',  style: TextStyle(color: AppColors.textHint, fontFamily: 'Cairo'))),
        ])),
      ]),
    );
  }
}

class _AppointmentsList extends StatelessWidget {
  final void Function(String id) onTap;
  const _AppointmentsList({required this.onTap});

  static const _data = [
    _AD(Assets.iconsClinicHospital, Color(0xFFE6F7F5), 'عيادة الشفاء التخصصية', 'د. سالم العتيبي • أسنان', ApptStatus.confirmed, 'الأحد 6 أبريل',   '10:00 ص', 'السالمية', 'appt-001'),
    _AD(Assets.iconsHeartCardiology,Color(0xFFEFF6FF), 'مركز الخليج للقلب',     'د. محمد الفضلي • قلب',   ApptStatus.pending,   'الاثنين 7 أبريل', '14:30',   'حولي',    'appt-002'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _data.length,
      itemBuilder: (_, i) {
        final a = _data[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            onTap: () => onTap(a.id),
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              Row(children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: a.iconBg, borderRadius: BorderRadius.circular(15)),
                  child: Center(
                    child: Image.asset(a.iconPath, width: 26, height: 26),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.clinic, style: AppTextStyles.bodyMd.copyWith(fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(a.doctor, style: AppTextStyles.caption),
                ])),
                StatusBadge(status: a.status),
              ]),
              const Divider(height: 24, color: AppColors.border),
              Row(children: [
                _MetaItem(Assets.iconsPatientNavAppointments, a.date),
                const SizedBox(width: 14),
                _MetaItem(Assets.iconsTimeClock, a.time),
                const SizedBox(width: 14),
                _MetaItem(Assets.iconsLocationPin, a.location),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _ActionBtn(label: 'إلغاء الحجز', bg: AppColors.redLight, color: AppColors.red)),
                const SizedBox(width: 10),
                Expanded(child: _ActionBtn(label: 'التفاصيل', bg: AppColors.pLight, color: AppColors.pPrimary, onTap: () => onTap(a.id))),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

class _MetaItem extends StatelessWidget {
  final String iconPath;
  final String text;
  const _MetaItem(this.iconPath, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Image.asset(iconPath, width: 12, height: 12),
      const SizedBox(width: 3),
      Text(text, style: AppTextStyles.label.copyWith(color: AppColors.textSub, fontSize: 11)),
    ]);
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color bg, color;
  final VoidCallback? onTap;
  const _ActionBtn({required this.label, required this.bg, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38, alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
        child: Text(label, style: AppTextStyles.label.copyWith(color: color, fontSize: 12)),
      ),
    );
  }
}

class _AD {
  final String iconPath, clinic, doctor, date, time, location, id;
  final Color iconBg;
  final ApptStatus status;
  const _AD(this.iconPath, this.iconBg, this.clinic, this.doctor, this.status, this.date, this.time, this.location, this.id);
}

// ═══════════════════════════════════════════════════════════════════
// APPOINTMENT DETAILS SCREEN
// [Routes.appointmentDetails] — arguments: String appointmentId
// ═══════════════════════════════════════════════════════════════════

class AppointmentDetailsScreen extends StatelessWidget {
  final String appointmentId;
  const AppointmentDetailsScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [

        // ── Hero ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.patientGradient),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 28),
            child: Column(children: [
              Row(children: [
                GhostBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Text('تفاصيل الموعد', style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70)),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                  ),
                  child: Center(
                    child: Image.asset(Assets.iconsClinicHospital, width: 30, height: 30),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('عيادة الشفاء التخصصية', style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text('أسنان • السالمية، الكويت', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                ])),
              ]),
            ]),
          ),
        ),

        // ── Status card ───────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
                  child: Center(
                    child: Image.asset(Assets.iconsCheckmarkDone, width: 20, height: 20),
                  ),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('حالة الموعد', style: AppTextStyles.label),
                  const SizedBox(height: 2),
                  Text('موعد مؤكد', style: AppTextStyles.h4.copyWith(color: AppColors.cPrimary)),
                ]),
              ]),
            ),
          ),
        ),

        // ── Quick actions ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(children: [
              _QuickAction(Assets.iconsPhoneCall,              'اتصال'),
              const SizedBox(width: 10),
              _QuickAction(Assets.iconsPatientNavAppointments,'التقويم'),
              const SizedBox(width: 10),
              _QuickAction(Assets.iconsDocumentFile,           'مشاركة'),
              const SizedBox(width: 10),
              _QuickAction(Assets.iconsLocationPin,            'الاتجاهات'),
            ]),
          ),
        ),

        // ── Appointment details ───────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('تفاصيل الموعد', style: AppTextStyles.label),
                const SizedBox(height: 14),
                InfoRow(icon: Icons.person_rounded,          iconBg: AppColors.pLight,   label: 'الطبيب',   value: 'د. سالم العتيبي'),
                InfoRow(icon: Icons.calendar_today_rounded,  iconBg: AppColors.pLight,   label: 'التاريخ',  value: 'الأحد، 6 أبريل 2026'),
                InfoRow(icon: Icons.access_time_rounded,     iconBg: AppColors.pLight,   label: 'الوقت',    value: '10:00 صباحاً'),
                InfoRow(icon: Icons.location_on_rounded,     iconBg: AppColors.pLight,   label: 'الموقع',   value: 'السالمية، شارع الخليج'),
                InfoRow(icon: Icons.medical_services_rounded,iconBg: AppColors.pLight,   label: 'التخصص',   value: 'أسنان تجميلية', isLast: true),
              ]),
            ),
          ),
        ),

        // ── Payment details ───────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('تفاصيل الدفع', style: AppTextStyles.label),
                const SizedBox(height: 14),
                InfoRow(icon: Icons.credit_card_rounded,  iconBg: AppColors.pLight,   label: 'رسوم الضمان',value: '5.000 د.ك'),
                InfoRow(icon: Icons.tag_rounded,           iconBg: AppColors.pLight,   label: 'رقم الحجز', value: '#MW-2026-0847'),
                InfoRow(icon: Icons.check_circle_rounded,  iconBg: AppColors.greenLight,label: 'الدفع',     value: 'تم الدفع ✓', isLast: true),
              ]),
            ),
          ),
        ),

        // ── Cancellation policy ───────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.amberLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('⚠️ سياسة الإلغاء', style: AppTextStyles.bodySm.copyWith(color: AppColors.amber, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('الإلغاء قبل 24 ساعة → استرداد كامل\nالإلغاء خلال 24 ساعة → لا يسترد المبلغ',
                    style: AppTextStyles.caption.copyWith(color: const Color(0xFF92580A), height: 1.7)),
              ]),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(
            child: AppButton(label: '🚫 إلغاء الموعد واسترداد المبلغ', bg: AppColors.redLight, textColor: AppColors.red),
          ),
        ),
      ]),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String iconPath;
  final String label;
  const _QuickAction(this.iconPath, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Image.asset(iconPath, width: 20, height: 20),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyles.label.copyWith(fontSize: 11)),
      ]),
    ));
  }
}
