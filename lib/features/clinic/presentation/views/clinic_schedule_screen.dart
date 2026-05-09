import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/appointment_model.dart';
import '../cubits/clinic_cubit.dart';
 
class ClinicScheduleScreen extends StatefulWidget {
  const ClinicScheduleScreen({super.key});
  @override
  State<ClinicScheduleScreen> createState() => _ClinicScheduleScreenState();
}

class _ClinicScheduleScreenState extends State<ClinicScheduleScreen> {
  int _selectedDay = 0;
  final List<DateTime> _days = [];

  @override
  void initState() {
    super.initState();
    _generateDays();
    _loadData();
  }

  void _generateDays() {
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      _days.add(now.add(Duration(days: i)));
    }
  }

  Future<void> _loadData() async {
    if (_days.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId != null && mounted) {
      // Ensure index is within bounds
      if (_selectedDay >= _days.length) _selectedDay = 0;
      
      final date = intl.DateFormat('yyyy-MM-dd').format(_days[_selectedDay]);
      context.read<ClinicCubit>().fetchAppointmentsByDate(
        clinicId: clinicId,
        date: date,
      );
    }
  }

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'اليوم';
    }
    try {
      return intl.DateFormat('EEEE', 'ar').format(date);
    } catch (_) {
      return '';
    }
  }

  ApptStatus _parseStatus(String status) {
    return switch (status.toLowerCase()) {
      'completed' || 'done' => ApptStatus.done,
      'confirmed' => ApptStatus.confirmed,
      'pending'   => ApptStatus.pending,
      'cancelled' => ApptStatus.cancelled,
      'waiting'   => ApptStatus.waiting,
      _           => ApptStatus.pending,
    };
  }

  Future<void> _selectCustomDate() async {
    if (_days.isEmpty) _generateDays();
    if (_days.isEmpty) return;

    final initialDate = (_selectedDay < _days.length) ? _days[_selectedDay] : _days[0];

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.cPrimary,
              onPrimary: Colors.white,
              onSurface: AppColors.text,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: AppColors.cPrimary),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Check if picked date is already in _days
      int index = -1;
      for (int i = 0; i < _days.length; i++) {
        if (_days[i].year == picked.year && _days[i].month == picked.month && _days[i].day == picked.day) {
          index = i;
          break;
        }
      }

      if (index != -1) {
        setState(() => _selectedDay = index);
      } else {
        // If not in range, regenerate _days around that date
        final List<DateTime> newDays = [];
        for (int i = 0; i < 7; i++) {
          newDays.add(picked.add(Duration(days: i)));
        }
        setState(() {
          _days.clear();
          _days.addAll(newDays);
          _selectedDay = 0;
        });
      }
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<ClinicCubit, ClinicState>(
        builder: (context, state) {
          final isLoading = state is ClinicLoading;
          final appointments = (state is ClinicLoaded) ? (state.appointments ?? <AppointmentModel>[]) : <AppointmentModel>[];

          return Column(children: [
            // ── Header ──────────────────────────────────────
            Container(
              color: AppColors.white,
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('إدارة الجدول', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w800)),
                        Text('اضغط على المريض لعرض التفاصيل', style: AppTextStyles.bodySm),
                      ],
                    ),
                    IconButton(
                      onPressed: _selectCustomDate,
                      padding: EdgeInsets.zero,
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.cPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cPrimary.withOpacity(0.2)),
                        ),
                        child: const Icon(Icons.calendar_month_rounded, color: AppColors.cPrimary, size: 22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Day selector
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _days.length,
                    itemBuilder: (_, i) {
                      final date = _days[i];
                      final isActive = _selectedDay == i;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedDay = i);
                          _loadData();
                        },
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
                            Text(_getDayName(date), style: AppTextStyles.label.copyWith(color: isActive ? Colors.white70 : AppColors.textSub, fontSize: 11)),
                            Text(intl.DateFormat('d').format(date), style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: isActive ? Colors.white : AppColors.text)),
                            if (isActive && isLoading)
                              const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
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
              child: isLoading && appointments.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : appointments.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy_rounded, size: 64, color: AppColors.border),
                    const SizedBox(height: 16),
                    Text('لا توجد مواعيد لهذا اليوم', style: AppTextStyles.body.copyWith(color: AppColors.textHint)),
                  ],
                ),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: appointments.length,
                itemBuilder: (_, i) {
                  final appt = appointments[i];
                  final status = _parseStatus(appt.status);
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      onTap: () => Navigator.pushNamed(context, Routes.clinicPatientDetail,
                          arguments: {
                            'patientId': appt.patientId ?? '', 
                            'initialStatus': status,
                            'appointment': appt,
                          }),
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Container(
                          width: 60, height: 46,
                          decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
                          child: Center(
                            child: Text(appt.time, 
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.cPrimary)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(appt.patient?.name ?? 'مريض', style: AppTextStyles.bodyMd),
                          Text(appt.doctor?.name ?? 'طبيب', style: AppTextStyles.caption),
                        ])),
                        _SchedStatusBadge(status: status),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ]);
        },
      ),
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

class _SchedStatusBadge extends StatelessWidget {
  final ApptStatus status;
  const _SchedStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      ApptStatus.done      => ('تم ✓',     AppColors.greenLight,  AppColors.green),
      ApptStatus.confirmed => ('مؤكد',     AppColors.cLight,      AppColors.cPrimary),
      ApptStatus.pending   => ('منتظر ⏳', AppColors.amberLight,  AppColors.amber),
      ApptStatus.cancelled => ('ملغي ✕',  AppColors.redLight,    AppColors.red),
      ApptStatus.waiting   => ('انتظار',   const Color(0xFFF3F0FF), const Color(0xFF7C3AED)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}