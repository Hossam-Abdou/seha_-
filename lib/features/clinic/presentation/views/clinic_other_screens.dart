import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/notification_service.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';
import '../cubits/clinic_cubit.dart';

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
// CLINIC ADD DOCTOR
// ═══════════════════════════════════════════════════════════════════

const _kSpecialties = [
  (1,  'أسنان',    '🦷'),
  (2,  'عيون',     '👁️'),
  (3,  'قلب',      '🫀'),
  (4,  'عظام',     '🦴'),
  (5,  'أعصاب',    '🧠'),
  (6,  'أطفال',    '👶'),
  (7,  'عام',      '🩺'),
  (8,  'جلدية',    '💊'),
  (9,  'أنف وأذن', '👂'),
  (10, 'رئة',      '🫁'),
];

class ClinicAddDoctorScreen extends StatefulWidget {
  const ClinicAddDoctorScreen({super.key});
  @override
  State<ClinicAddDoctorScreen> createState() => _ClinicAddDoctorScreenState();
}

// per-day working hours entry
class _WHEntry {
  bool isOpen;
  String from;
  String to;
  _WHEntry({required this.isOpen, required this.from, required this.to});
  _WHEntry copyWith({bool? isOpen, String? from, String? to}) =>
      _WHEntry(isOpen: isOpen ?? this.isOpen, from: from ?? this.from, to: to ?? this.to);
}

class _ClinicAddDoctorScreenState extends State<ClinicAddDoctorScreen> {
  final _nameCtrl  = TextEditingController();
  final _bioCtrl   = TextEditingController();
  final _yearsCtrl = TextEditingController();
  int?  _specialtyId;
  bool  _isAvailable = true;

  // Working hours — key = API day key, value = entry
  static const _dayOrder = ['saturday','sunday','monday','tuesday','wednesday','thursday','friday'];
  static const _dayAr    = {'saturday':'السبت','sunday':'الأحد','monday':'الاثنين','tuesday':'الثلاثاء','wednesday':'الأربعاء','thursday':'الخميس','friday':'الجمعة'};
  late final Map<String, _WHEntry> _wh = {
    for (final d in _dayOrder) d: _WHEntry(isOpen: d != 'thursday' && d != 'friday', from: '09:00', to: '17:00'),
  };

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _yearsCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
    backgroundColor: AppColors.red, behavior: SnackBarBehavior.floating, shape: const StadiumBorder(),
  ));

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) { _toast('أدخل اسم الطبيب'); return; }
    if (_specialtyId == null)          { _toast('اختر تخصص الطبيب'); return; }
    final prefs   = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId == null || !mounted) return;
    // Build working_hours payload
    final Map<String, dynamic> workingHours = {};
    for (final d in _dayOrder) {
      final e = _wh[d]!;
      workingHours[d] = e.isOpen ? {'from': e.from, 'to': e.to} : null;
    }
    context.read<ClinicCubit>().addDoctor(
      clinicId:        clinicId,
      name:            _nameCtrl.text.trim(),
      specialtyId:     _specialtyId,
      bio:             _bioCtrl.text.trim().isNotEmpty ? _bioCtrl.text.trim() : null,
      yearsExperience: int.tryParse(_yearsCtrl.text.trim()),
      isAvailable:     _isAvailable,
      workingHours:    workingHours,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClinicCubit, ClinicState>(
      listener: (context, state) {
        if (state is ClinicActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            backgroundColor: AppColors.green, behavior: SnackBarBehavior.floating, shape: const StadiumBorder(),
          ));
          Navigator.pop(context);
        } else if (state is ClinicError) {
          _toast(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          leading: AppBackButton(onTap: () => Navigator.pop(context)),
          title: Column(children: [
            Text('إضافة طبيب', style: AppTextStyles.h4),
            Text('أضف طبيباً جديداً للعيادة', style: AppTextStyles.caption),
          ]),
          backgroundColor: AppColors.white,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.border),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Avatar ──────────────────────────────────────
            Center(child: Stack(children: [
              Container(
                width: 84, height: 84,
                decoration: BoxDecoration(color: AppColors.cLight, shape: BoxShape.circle),
                child: Center(child: Image.asset(Assets.iconsDoctorMale, width: 44, height: 44)),
              ),
              Positioned(bottom: 0, left: 0,
                  child: Container(
                    width: 28, height: 28,
                    decoration: const BoxDecoration(color: AppColors.cPrimary, shape: BoxShape.circle),
                    child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                  )),
            ])),
            const SizedBox(height: 24),

            // ── Info card ────────────────────────────────────
            AppCard(padding: EdgeInsets.zero, child: Column(children: [
              _AddDoctorField(label: 'الاسم الكامل', hint: 'د. اسم الطبيب',
                  controller: _nameCtrl, icon: Icons.person_outline_rounded),
              const Divider(height: 1, color: AppColors.border),
              _AddDoctorField(label: 'سنوات الخبرة', hint: '10',
                  controller: _yearsCtrl, icon: Icons.workspace_premium_outlined,
                  keyboardType: TextInputType.number),
              const Divider(height: 1, color: AppColors.border),
              _AddDoctorField(label: 'نبذة عن الطبيب', hint: 'تخصصات، شهادات، خبرات...',
                  controller: _bioCtrl, icon: Icons.info_outline_rounded, maxLines: 3),
            ])),

            const SizedBox(height: 20),

            // ── Specialty ────────────────────────────────────
            Text('التخصص الطبي *', style: AppTextStyles.bodyMd),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8,
              children: _kSpecialties.map((s) {
                final (id, name, icon) = s;
                final sel = _specialtyId == id;
                return GestureDetector(
                  onTap: () => setState(() => _specialtyId = id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.cPrimary : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: sel ? AppColors.cPrimary : AppColors.border, width: sel ? 2 : 1.5),
                      boxShadow: sel ? [BoxShadow(color: AppColors.cPrimary.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))] : [],
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(icon, style: const TextStyle(fontSize: 17)),
                      const SizedBox(width: 6),
                      Text(name, style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 13, color: sel ? Colors.white : AppColors.text)),
                    ]),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // ── Working hours ────────────────────────────────
            Text('ساعات العمل', style: AppTextStyles.bodyMd),
            const SizedBox(height: 4),
            Text('حدد أيام وساعات عمل الطبيب', style: AppTextStyles.caption),
            const SizedBox(height: 12),
            ..._dayOrder.map((dayKey) {
              final e = _wh[dayKey]!;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: e.isOpen ? AppColors.cPrimary.withOpacity(0.35) : AppColors.border,
                    width: e.isOpen ? 1.5 : 1,
                  ),
                ),
                child: Column(children: [
                  // day toggle row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: e.isOpen ? AppColors.cPrimary : AppColors.bg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(child: Text(
                          _dayAr[dayKey]![0],
                          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 14,
                              color: e.isOpen ? Colors.white : AppColors.textHint),
                        )),
                      ),
                      const SizedBox(width: 12),
                      Text(_dayAr[dayKey]!, style: AppTextStyles.bodyMd.copyWith(
                          color: e.isOpen ? AppColors.text : AppColors.textHint)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _wh[dayKey] = e.copyWith(isOpen: !e.isOpen)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44, height: 24,
                          decoration: BoxDecoration(
                            color: e.isOpen ? AppColors.cPrimary : AppColors.border,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 200),
                            alignment: e.isOpen ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(margin: const EdgeInsets.all(3), width: 18, height: 18,
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                          ),
                        ),
                      ),
                    ]),
                  ),
                  // time pickers — only when open
                  if (e.isOpen) ...[
                    const Divider(height: 1, color: Color(0x0F000000)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(children: [
                        Expanded(child: _TimePill(
                          label: 'من',
                          time: e.from,
                          onTap: () async {
                            final parts = e.from.split(':');
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
                            );
                            if (picked != null) {
                              setState(() => _wh[dayKey] = e.copyWith(
                                from: '${picked.hour.toString().padLeft(2,'0')}:${picked.minute.toString().padLeft(2,'0')}',
                              ));
                            }
                          },
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _TimePill(
                          label: 'إلى',
                          time: e.to,
                          onTap: () async {
                            final parts = e.to.split(':');
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
                            );
                            if (picked != null) {
                              setState(() => _wh[dayKey] = e.copyWith(
                                to: '${picked.hour.toString().padLeft(2,'0')}:${picked.minute.toString().padLeft(2,'0')}',
                              ));
                            }
                          },
                        )),
                      ]),
                    ),
                  ],
                ]),
              );
            }),

            const SizedBox(height: 20),

            // ── Availability toggle ──────────────────────────
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: _isAvailable ? AppColors.greenLight : AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _isAvailable ? Icons.check_circle_outline_rounded : Icons.pause_circle_outline_rounded,
                    color: _isAvailable ? AppColors.green : AppColors.textHint, size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('متاح للحجز', style: AppTextStyles.bodyMd),
                  Text(_isAvailable ? 'الطبيب يقبل مواعيد جديدة' : 'الطبيب غير متاح حالياً',
                      style: AppTextStyles.caption.copyWith(
                          color: _isAvailable ? AppColors.green : AppColors.textHint)),
                ])),
                GestureDetector(
                  onTap: () => setState(() => _isAvailable = !_isAvailable),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 48, height: 26,
                    decoration: BoxDecoration(
                      color: _isAvailable ? AppColors.green : AppColors.border,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 220),
                      alignment: _isAvailable ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(margin: const EdgeInsets.all(3), width: 20, height: 20,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    ),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 28),

            BlocBuilder<ClinicCubit, ClinicState>(
              builder: (context, state) {
                final loading = state is ClinicLoading;
                return AppButton(
                  label: '+ إضافة الطبيب',
                  bg: AppColors.cPrimary,
                  isLoading: loading,
                  onTap: loading ? null : _submit,
                );
              },
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}

class _AddDoctorField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  const _AddDoctorField({
    required this.label, required this.hint,
    required this.controller, required this.icon,
    this.keyboardType, this.maxLines = 1,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.cPrimary),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            textAlign: TextAlign.right,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: AppTextStyles.body.copyWith(fontSize: 15, color: AppColors.text),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.body.copyWith(color: AppColors.textHint, fontSize: 13),
              filled: true, fillColor: AppColors.bg, isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm), borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm), borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm), borderSide: const BorderSide(color: AppColors.cPrimary, width: 2)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ])),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// CLINIC NOTIFICATIONS  [Routes.clinicNotifications]
// ═══════════════════════════════════════════════════════════════════

class _TimePill extends StatelessWidget {
  final String label, time;
  final VoidCallback onTap;
  const _TimePill({required this.label, required this.time, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          const Icon(Icons.access_time_rounded, color: AppColors.cPrimary, size: 16),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.textHint, fontWeight: FontWeight.w600)),
            Text(time, style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.cPrimary)),
          ]),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// CLINIC NOTIFICATIONS SCREEN  (live — reads from Supabase)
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

  @override
  void initState() {
    super.initState();
    _load();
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
    await _load();
  }

  (String, Color) _iconFor(String? type) {
    switch (type) {
      case 'appointment': return (Assets.iconsPatientNavAppointments, AppColors.cLight);
      case 'cancelled':   return (Assets.iconsBusyUnavailable,        AppColors.redLight);
      case 'payment':     return (Assets.iconsPriceMoney,             AppColors.greenLight);
      case 'report':      return (Assets.iconsStatsChart,             AppColors.amberLight);
      case 'subscription':return (Assets.iconsPremiumDiamond,         AppColors.amberLight);
      default:            return (Assets.iconsNotificationBell,       AppColors.cLight);
    }
  }

  String _timeAgo(String? iso) {
    if (iso == null) return '';
    try {
      final dt   = DateTime.parse(iso).toLocal();
      final diff  = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours  < 24) return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays   <  7) return 'منذ ${diff.inDays} يوم';
      return 'منذ ${(diff.inDays / 7).floor()} أسبوع';
    } catch (_) { return ''; }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => n['is_read'] == false).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text('الإشعارات', style: AppTextStyles.h4),
        backgroundColor: AppColors.white,
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text('تحديد الكل مقروء',
                  style: AppTextStyles.label
                      .copyWith(color: AppColors.cPrimary)),
            ),
        ],
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.border)),
      ),
      body: _loading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.cPrimary))
          : _error != null
          ? Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_error!, style: AppTextStyles.body),
            const SizedBox(height: 12),
            TextButton(
                onPressed: _load,
                child: const Text('إعادة المحاولة')),
          ]))
          : _items.isEmpty
          ? Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🔔', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('لا توجد إشعارات',
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSub)),
          ]))
          : RefreshIndicator(
        onRefresh: _load,
        color: AppColors.cPrimary,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _items.length,
          separatorBuilder: (_, __) =>
          const Divider(height: 1, color: AppColors.border),
          itemBuilder: (_, i) {
            final n        = _items[i];
            final isUnread  = n['is_read'] == false;
            final (iconPath, iconBg) =
            _iconFor(n['type']?.toString());
            return GestureDetector(
              onTap: () async {
                if (isUnread) {
                  await NotificationService.instance
                      .markRead(n['id'].toString());
                  setState(() => _items[i]['is_read'] = true);
                }
              },
              child: Container(
                color: isUnread
                    ? AppColors.cLight.withOpacity(0.4)
                    : Colors.transparent,
                padding: const EdgeInsets.all(16),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius:
                            BorderRadius.circular(14)),
                        child: Center(
                            child: Image.asset(iconPath,
                                width: 20, height: 20)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(n['title']?.toString() ?? '',
                                    style: AppTextStyles.bodyMd),
                                const SizedBox(height: 4),
                                Text(n['body']?.toString() ?? '',
                                    style: AppTextStyles.bodySm
                                        .copyWith(height: 1.5)),
                                const SizedBox(height: 6),
                                Text(
                                  _timeAgo(n['created_at']?.toString()),
                                  style: AppTextStyles.label.copyWith(
                                      color: isUnread
                                          ? AppColors.cPrimary
                                          : AppColors.textHint),
                                ),
                              ])),
                      if (isUnread)
                        Container(
                            width: 8, height: 8,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: const BoxDecoration(
                                color: AppColors.cPrimary,
                                shape: BoxShape.circle)),
                    ]),
              ),
            );
          },
        ),
      ),
    );
  }
}