import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';

// Maps _SchedStatus → ApptStatus so we can pass it to the detail screen
ApptStatus _toApptStatus(_SchedStatus s) => switch (s) {
  _SchedStatus.done      => ApptStatus.done,
  _SchedStatus.confirmed => ApptStatus.confirmed,
  _SchedStatus.pending   => ApptStatus.pending,
  _SchedStatus.cancelled => ApptStatus.cancelled,
  _SchedStatus.waiting   => ApptStatus.waiting,
};

class ClinicScheduleScreen extends StatefulWidget {
  const ClinicScheduleScreen({super.key});
  @override
  State<ClinicScheduleScreen> createState() => _ClinicScheduleScreenState();
}

class _ClinicScheduleScreenState extends State<ClinicScheduleScreen> {
  int _selectedDay = 0;

  static const _days = [
    ('أحد',    '6',  12),
    ('اثنين',  '7',  8),
    ('ثلاثاء', '8',  10),
    ('أربعاء', '9',  6),
    ('خميس',   '10', 9),
  ];

  static const _schedule = [
    _SchedItem('أحمد الكندري',  'د. سالم العتيبي • أسنان تجميلية',  '9:30',  'ص', _SchedStatus.done,      'p-001'),
    _SchedItem('فاطمة العنزي', 'د. نورة المطيري • تقويم',            '10:00', 'ص', _SchedStatus.confirmed, 'p-002'),
    _SchedItem('محمد الشمري',  'د. فهد الرشيدي • جراحة فم',          '10:30', 'ص', _SchedStatus.pending,   'p-003'),
    _SchedItem('نوف المطيري',  'د. سالم العتيبي • أسنان',            '11:00', 'ص', _SchedStatus.confirmed, 'p-004'),
    _SchedItem('خالد البدر',   'د. نورة المطيري • تقويم',             '4:00',  'م', _SchedStatus.cancelled, 'p-005'),
    _SchedItem('سارة العجمي',  'د. فهد الرشيدي • جراحة',             '4:30',  'م', _SchedStatus.waiting,   'p-006'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(children: [
        // ── Header ──────────────────────────────────────
        Container(
          color: AppColors.white,
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('إدارة الجدول', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w800)),
            Text('اضغط على المريض لعرض التفاصيل', style: AppTextStyles.bodySm),
            const SizedBox(height: 14),
            // Day selector
            SizedBox(
              height: MediaQuery.sizeOf(context).height*0.1,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                itemBuilder: (_, i) {
                  final (dayName, num, count) = _days[i];
                  final isActive = _selectedDay == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: EdgeInsets.only(left: i < _days.length - 1 ? 10 : 0),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.cPrimary : AppColors.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isActive ? AppColors.cPrimary : AppColors.border, width: 1.5),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(dayName, style: AppTextStyles.label.copyWith(color: isActive ? Colors.white70 : AppColors.textSub, fontSize: 11)),
                        Text(num, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: isActive ? Colors.white : AppColors.text)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: isActive ? Colors.white.withOpacity(0.2) : AppColors.cLight,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text('$count', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.cPrimary)),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // Legend
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: const [
                _LegendChip('تم ✓',     AppColors.greenLight,  AppColors.green),
                SizedBox(width: 6),
                _LegendChip('مؤكد',     AppColors.cLight,      AppColors.cPrimary),
                SizedBox(width: 6),
                _LegendChip('منتظر ⏳', AppColors.amberLight,  AppColors.amber),
                SizedBox(width: 6),
                _LegendChip('ملغي ✕',  AppColors.redLight,    AppColors.red),
              ]),
            ),
            const SizedBox(height: 10),
          ]),
        ),

        // ── Schedule list ────────────────────────────────
        Expanded(
          child: ListView.builder(
            physics: BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: _schedule.length,
            itemBuilder: (_, i) {
              final s = _schedule[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => Navigator.pushNamed(context, Routes.clinicPatientDetail,
                      arguments: {'id': s.patientId, 'status': _toApptStatus(s.status)}),
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(s.time, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.cPrimary)),
                        Text(s.period, style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.cPrimary)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.patient, style: AppTextStyles.bodyMd),
                      Text(s.doctor, style: AppTextStyles.caption),
                    ])),
                    _SchedStatusBadge(status: s.status),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color bg, fg;
  const _LegendChip(this.label, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

enum _SchedStatus { done, confirmed, pending, cancelled, waiting }

class _SchedStatusBadge extends StatelessWidget {
  final _SchedStatus status;
  const _SchedStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      _SchedStatus.done      => ('تم ✓',     AppColors.greenLight,  AppColors.green),
      _SchedStatus.confirmed => ('مؤكد',     AppColors.cLight,      AppColors.cPrimary),
      _SchedStatus.pending   => ('منتظر ⏳', AppColors.amberLight,  AppColors.amber),
      _SchedStatus.cancelled => ('ملغي ✕',  AppColors.redLight,    AppColors.red),
      _SchedStatus.waiting   => ('انتظار',   const Color(0xFFF3F0FF), const Color(0xFF7C3AED)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _SchedItem {
  final String patient, doctor, time, period, patientId;
  final _SchedStatus status;
  const _SchedItem(this.patient, this.doctor, this.time, this.period, this.status, this.patientId);
}