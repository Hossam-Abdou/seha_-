import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

class ClinicDashboardScreen extends StatelessWidget {
  const ClinicDashboardScreen({super.key});

  static const _appts = [
    _ApptRow('أحمد الكندري',  'د. سالم • أسنان تجميلية', '10:00', 'ص', _ClinicApptStatus.confirmed, 'p-001'),
    _ApptRow('فاطمة العنزي', 'د. نورة • تقويم',           '10:30', 'ص', _ClinicApptStatus.pending,   'p-002'),
    _ApptRow('محمد الشمري',  'د. فهد • جراحة فم',         '11:00', 'ص', _ClinicApptStatus.waiting,   'p-003'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [

        // ── Blue header ─────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [AppColors.cPrimary, AppColors.cAccent],
              ),
            ),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 22),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('عيادة الشفاء التخصصية', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('الأحد، 6 أبريل 2026', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
              ])),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, Routes.clinicNotifications),
                child: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5)),
                  child: Center(
                    child: Image.asset(Assets.iconsNotificationBell, width: 20, height: 20),
                  ),
                ),
              ),
            ]),
          ),
        ),

        // ── Stats row ────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(children: [
              _StatCard('12', 'اليوم',   AppColors.cPrimary),
              const SizedBox(width: 10),
              _StatCard('9',  'تم',      AppColors.green),
              const SizedBox(width: 10),
              _StatCard('1',  'منتظر',   AppColors.amber),
              const SizedBox(width: 10),
              _StatCard('2',  'إلغاء',   AppColors.red),
            ]),
          ),
        ),

        // ── Progress card ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  Text('نسبة الإنجاز اليوم', style: AppTextStyles.bodyMd),
                  const Spacer(),
                  Text('9 / 12', style: AppTextStyles.bodyMd.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: const LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 8,
                    backgroundColor: AppColors.cLight,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.cPrimary),
                  ),
                ),
              ]),
            ),
          ),
        ),

        // ── Upcoming appointments ─────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(children: [
              Text('المواعيد القادمة', style: AppTextStyles.h4),
              const Spacer(),
              GestureDetector(
                child: Text('عرض الكل', style: AppTextStyles.bodySm.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) {
              final a = _appts[i];
              return Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, i < _appts.length - 1 ? 10 : 24),
                child: _ClinicApptCard(
                  name: a.name, doctor: a.doctor,
                  time: a.time, period: a.period, status: a.status,
                  onTap: () => Navigator.pushNamed(context, Routes.clinicPatientDetail, arguments: a.patientId),
                ),
              );
            },
            childCount: _appts.length,
          ),
        ),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number, label;
  final Color color;
  const _StatCard(this.number, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(children: [
        Text(number, style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.label),
      ]),
    ));
  }
}

class _ClinicApptCard extends StatelessWidget {
  final String name, doctor, time, period;
  final _ClinicApptStatus status;
  final VoidCallback? onTap;
  const _ClinicApptCard({required this.name, required this.doctor, required this.time, required this.period, required this.status, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        // Time badge
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(time, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.cPrimary)),
            Text(period, style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.cPrimary)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: AppTextStyles.bodyMd),
          const SizedBox(height: 2),
          Text(doctor, style: AppTextStyles.caption),
        ])),
        _ClinicStatusBadge(status: status),
        const SizedBox(width: 8),
        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
      ]),
    );
  }
}

// ── Clinic appointment status badge ──────────────────────────────────────

enum _ClinicApptStatus { confirmed, pending, waiting, done, cancelled }

class _ClinicStatusBadge extends StatelessWidget {
  final _ClinicApptStatus status;
  const _ClinicStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      _ClinicApptStatus.confirmed => ('مؤكد',      AppColors.cLight,    AppColors.cPrimary),
      _ClinicApptStatus.pending   => ('منتظر',     AppColors.amberLight, AppColors.amber),
      _ClinicApptStatus.waiting   => ('بالعيادة', const Color(0xFFF3F0FF), const Color(0xFF7C3AED)),
      _ClinicApptStatus.done      => ('تم ✓',      AppColors.greenLight,  AppColors.green),
      _ClinicApptStatus.cancelled => ('ملغي',      AppColors.redLight,    AppColors.red),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _ApptRow {
  final String name, doctor, time, period, patientId;
  final _ClinicApptStatus status;
  const _ApptRow(this.name, this.doctor, this.time, this.period, this.status, this.patientId);
}
