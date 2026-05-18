import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/doctor_model.dart';
import '../../../../data/models/working_hours_model.dart';
import '../cubits/clinic_cubit.dart';

// ─────────────────────────────────────────────────────────────────────────────
// UpdateDoctorScheduleScreen
// Route args: DoctorModel
// Lets clinic edit working hours per day + toggle days on/off
// Calls PUT /doctors/:id/schedule  (partial update)
// ─────────────────────────────────────────────────────────────────────────────
class UpdateDoctorScheduleScreen extends StatefulWidget {
  final DoctorModel doctor;
  const UpdateDoctorScheduleScreen({super.key, required this.doctor});

  @override
  State<UpdateDoctorScheduleScreen> createState() => _UpdateDoctorScheduleScreenState();
}

class _UpdateDoctorScheduleScreenState extends State<UpdateDoctorScheduleScreen> {
  static const _allDays = [
    'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
  ];

  static const _dayLabels = {
    'saturday':  'السبت',
    'sunday':    'الأحد',
    'monday':    'الاثنين',
    'tuesday':   'الثلاثاء',
    'wednesday': 'الأربعاء',
    'thursday':  'الخميس',
    'friday':    'الجمعة',
  };

  // Local state: one entry per day
  final Map<String, _DayEntry> _days = {};

  @override
  void initState() {
    super.initState();
    _initFromDoctor();
  }

  void _initFromDoctor() {
    final wh = widget.doctor.workingHours?.days ?? {};
    for (final day in _allDays) {
      final cfg = wh[day];
      final isOpen = cfg?.isOpen ?? false;
      _days[day] = _DayEntry(
        isOpen: isOpen,
        from: cfg?.from ?? '09:00',
        to:   cfg?.to   ?? '17:00',
      );
    }
  }

  // ── Build payload for API ─────────────────────────────────
  Map<String, dynamic> _buildPayload() {
    final Map<String, dynamic> wh = {};
    for (final day in _allDays) {
      final e = _days[day]!;
      wh[day] = e.isOpen
          ? {'from': e.from, 'to': e.to}
          : null;
    }
    return wh;
  }

  Future<void> _save() async {
    final payload = _buildPayload();
    context.read<ClinicCubit>().updateDoctorSchedule(
      doctorId: widget.doctor.id,
      workingHours: payload,
      offDays: _days.entries.where((e) => !e.value.isOpen).map((e) => e.key).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClinicCubit, ClinicState>(
      listener: (context, state) {
        if (state is ClinicActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.green,
              behavior: SnackBarBehavior.floating,
              shape: const StadiumBorder(),
            ),
          );
          Navigator.pop(context);
        } else if (state is ClinicError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.red,
              behavior: SnackBarBehavior.floating,
              shape: const StadiumBorder(),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.cPrimary, AppColors.cAccent],
                  ),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 12,
                  bottom: 28,
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      GhostBackButton(onTap: () => Navigator.pop(context)),
                      const Spacer(),
                    ]),
                    const SizedBox(height: 16),
                    const Text('جدول عمل الطبيب',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(widget.doctor.name,
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8))),
                  ],
                ),
              ),
            ),

            // ── Days list ────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Info banner
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.pMid),
                    ),
                    child: Row(children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.cPrimary, size: 18),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'فعّل الأيام وحدد وقت البداية والنهاية. الأيام المعطّلة تُرسَل كـ null.',
                          style: TextStyle(
                              fontFamily: 'Cairo', fontSize: 12,
                              color: AppColors.cPrimary, height: 1.5),
                        ),
                      ),
                    ]),
                  ),

                  // Day cards
                  ..._allDays.map((day) => _DayCard(
                        day: day,
                        label: _dayLabels[day]!,
                        entry: _days[day]!,
                        onChanged: (updated) => setState(() => _days[day] = updated),
                      )),

                  const SizedBox(height: 24),

                  // Save button
                  BlocBuilder<ClinicCubit, ClinicState>(
                    builder: (context, state) {
                      final loading = state is ClinicLoading;
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: loading ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cPrimary,
                            disabledBackgroundColor: AppColors.pMid,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white),
                                )
                              : const Text('حفظ الجدول',
                                  style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Per-day state ─────────────────────────────────────────
class _DayEntry {
  bool isOpen;
  String from;
  String to;
  _DayEntry({required this.isOpen, required this.from, required this.to});
  _DayEntry copyWith({bool? isOpen, String? from, String? to}) =>
      _DayEntry(isOpen: isOpen ?? this.isOpen, from: from ?? this.from, to: to ?? this.to);
}

// ── Day card widget ───────────────────────────────────────
class _DayCard extends StatelessWidget {
  final String day;
  final String label;
  final _DayEntry entry;
  final ValueChanged<_DayEntry> onChanged;

  const _DayCard({
    required this.day,
    required this.label,
    required this.entry,
    required this.onChanged,
  });

  Future<void> _pickTime(BuildContext context, bool isFrom) async {
    final parts = isFrom ? entry.from.split(':') : entry.to.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
    );
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      onChanged(isFrom
          ? entry.copyWith(from: formatted)
          : entry.copyWith(to: formatted));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: entry.isOpen ? AppColors.cPrimary.withOpacity(0.3) : AppColors.border,
          width: entry.isOpen ? 1.5 : 1,
        ),
        boxShadow: entry.isOpen
            ? [BoxShadow(color: AppColors.cPrimary.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]
            : [],
      ),
      child: Column(
        children: [
          // ── Header row (day name + toggle) ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: entry.isOpen ? AppColors.cPrimary : AppColors.bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    label[0], // first letter
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: entry.isOpen ? Colors.white : AppColors.textHint,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: entry.isOpen ? AppColors.text : AppColors.textHint,
                  )),
              const Spacer(),
              // Toggle
              GestureDetector(
                onTap: () => onChanged(entry.copyWith(isOpen: !entry.isOpen)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 48,
                  height: 26,
                  decoration: BoxDecoration(
                    color: entry.isOpen ? AppColors.cPrimary : AppColors.border,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 220),
                    alignment: entry.isOpen ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ),
            ]),
          ),

          // ── Time pickers (only when open) ──
          if (entry.isOpen) ...[
            const Divider(height: 1, color: Color(0x14000000)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                Expanded(
                  child: _TimeTile(
                    label: 'من',
                    time: entry.from,
                    onTap: () => _pickTime(context, true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeTile(
                    label: 'إلى',
                    time: entry.to,
                    onTap: () => _pickTime(context, false),
                  ),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimeTile({required this.label, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          const Icon(Icons.access_time_rounded, color: AppColors.cPrimary, size: 18),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 10,
                    color: AppColors.textHint, fontWeight: FontWeight.w600)),
            Text(time,
                style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 16,
                    fontWeight: FontWeight.w800, color: AppColors.cPrimary)),
          ]),
        ]),
      ),
    );
  }
}
