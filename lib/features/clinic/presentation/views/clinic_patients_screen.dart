import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/appointment_model.dart';
import '../cubits/clinic_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../data/models/patient_model.dart';
import 'add_medical_record_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// PATIENTS LIST
// ═══════════════════════════════════════════════════════════════════

class ClinicPatientsScreen extends StatefulWidget {
  const ClinicPatientsScreen({super.key});
  @override
  State<ClinicPatientsScreen> createState() => _ClinicPatientsScreenState();
}

class _ClinicPatientsScreenState extends State<ClinicPatientsScreen> {
  final _ctrl = TextEditingController();
  bool _hasText = false;
  List<PatientModel> _lastLoadedPatients = [];

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() => _hasText = _ctrl.text.isNotEmpty));
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId != null && mounted) {
      context.read<ClinicCubit>().fetchClinicPatients(clinicId);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<ClinicCubit, ClinicState>(
        builder: (context, state) {
          final List<PatientModel> patients = (state is ClinicLoaded ? state.patients : null) ??
              (state is ClinicLoading ? state.homeData?.upcomingAppointments?.map((e) => e.patient).whereType<PatientModel>().toList() : null) ??
              _lastLoadedPatients;

          if (state is ClinicLoaded && state.patients != null) {
            _lastLoadedPatients = state.patients!;
          }

          bool isLoading = state is ClinicLoading && patients.isEmpty;

          final filtered = patients.where((p) {
            if (_ctrl.text.isEmpty) return true;
            return p.name.contains(_ctrl.text) || p.phone.contains(_ctrl.text);
          }).toList();

          return Column(children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.cPrimary, AppColors.cAccent],
                ),
              ),
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 20,
                  left: 20,
                  bottom: 20),
              child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('المرضى',
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 2),
                Text('جميع مرضى العيادة (${patients.length})',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8))),
                const SizedBox(height: 18),
                Row(
                    children: [
                      Expanded(
                          child: TextField(
                            onTapUpOutside: (event) => FocusScope.of(context).unfocus(),
                            controller: _ctrl,
                            style: const TextStyle(
                                fontFamily: 'Cairo', color: Colors.white),
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                                borderRadius: const BorderRadius.all(Radius.circular(12)),
                              ),
                              focusedBorder:  OutlineInputBorder(
                                borderSide: BorderSide(color:Colors.white.withOpacity(0.2)),
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              prefixIcon: const Icon(Icons.search_rounded,color: Colors.white70, size: 20,),
                              fillColor: Colors.transparent,
                              hintText: 'ابحث بالاسم أو رقم الجوال...',
                              hintStyle: const TextStyle(
                                  fontFamily: 'Cairo',
                                  color: Colors.white54,
                                  fontSize: 13),
                              border: InputBorder.none,
                            ),
                          )),
                      if (_hasText)
                        GestureDetector(
                            onTap: () => _ctrl.clear(),
                            child: const Icon(Icons.close,
                                size: 20, color: Colors.white70)),
                    ]),
              ]),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(Assets.iconsPatientPerson,
                        width: 64, height: 64, color: AppColors.border),
                    const SizedBox(height: 16),
                    Text(_hasText ? 'لا توجد نتائج للبحث' : 'لا يوجد مرضى حالياً',
                        style: AppTextStyles.body),
                  ],
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final p = filtered[i];
                  return _PatientItem(
                    patient: p,
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.clinicPatientDetail,
                      arguments: {'patientId': p.id},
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

class _PatientItem extends StatelessWidget {
  final PatientModel patient;
  final VoidCallback onTap;
  const _PatientItem({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              color: AppColors.cLight, borderRadius: BorderRadius.circular(14)),
          child: Center(
              child:
              Image.asset(Assets.iconsPatientPerson, width: 26, height: 26)),
        ),
        const SizedBox(width: 14),
        Expanded(
            child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(patient.name,
                  style:
                  const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text(patient.phone,
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: AppColors.textHint, fontSize: 13)),
            ])),
        const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppColors.border),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PATIENT DETAILS
// ═══════════════════════════════════════════════════════════════════

class ClinicPatientDetailScreen extends StatefulWidget {
  final String patientId;
  final ApptStatus initialStatus;
  final AppointmentModel? appointment;

  const ClinicPatientDetailScreen({
    super.key,
    required this.patientId,
    this.initialStatus = ApptStatus.pending,
    this.appointment,
  });

  @override
  State<ClinicPatientDetailScreen> createState() =>
      _ClinicPatientDetailScreenState();
}

class _ClinicPatientDetailScreenState extends State<ClinicPatientDetailScreen> {
  late ApptStatus _status;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId != null && mounted) {
      context.read<ClinicCubit>().fetchPatientDetails(
        clinicId: clinicId,
        patientId: widget.patientId,
      );
      context.read<ClinicCubit>().fetchClinicHome(clinicId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = switch (_status) {
      ApptStatus.pending => ('بانتظار التأكيد', AppColors.amber),
      ApptStatus.confirmed => ('مؤكد', AppColors.cPrimary),
      ApptStatus.waiting => ('بالعيادة الآن', const Color(0xFF7C3AED)),
      ApptStatus.done => ('تم بنجاح', AppColors.green),
      ApptStatus.cancelled => ('ملغي', AppColors.red),
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<ClinicCubit, ClinicState>(
        listener: (context, state) {
          if (state is ClinicActionSuccess) {
            _loadData(); // Refresh patient details and home
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo'))),
            );
          } else if (state is ClinicError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo'))),
            );
          }
        },
        builder: (context, state) {
          final loadedState = state is ClinicLoaded ? state : null;
          final patientData = loadedState?.patientDetails;
          final patientAppointments = loadedState?.patientAppointments ?? <AppointmentModel>[];
          final summary = loadedState?.patientSummary;
          final isLoading = state is ClinicLoading;

          // Reactive status: find the current appointment in the state to get its latest status
          final currentAppt = patientAppointments.cast<AppointmentModel?>().firstWhere(
            (a) => a?.id == widget.appointment?.id,
            orElse: () => widget.appointment,
          );
          
          if (currentAppt != null) {
            _status = ApptStatusX.fromString(currentAppt.status);
          }

          final String patientName = patientData?.name ?? widget.appointment?.patient?.name ?? 'جاري التحميل...';
          final String patientPhone = patientData?.phone ?? widget.appointment?.patient?.phone ?? '...';

          return CustomScrollView(physics: const ClampingScrollPhysics(), slivers: [
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.cPrimary, AppColors.cAccent]),
                ),
                padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 12,
                    right: 20,
                    left: 20,
                    bottom: 24),
                child: Column(children: [
                  Row(children: [
                    GhostBackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 10),
                    Text('تفاصيل المريض',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8))),
                    const Spacer(),
                    _buildStatusPicker(statusLabel, statusColor, isLoading),
                  ]),
                  const SizedBox(height: 18),
                  Row(children: [
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)),
                      child: Center(child: Image.asset(Assets.iconsPatientPerson, width: 30, height: 30)),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (isLoading && patientData == null) ...[
                        Shimmer.fromColors(baseColor: Colors.white24, highlightColor: Colors.white10, child: Container(width: 120, height: 18, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)))),
                        const SizedBox(height: 6),
                        Shimmer.fromColors(baseColor: Colors.white24, highlightColor: Colors.white10, child: Container(width: 80, height: 13, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)))),
                      ] else ...[
                        Text(patientName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                        Text(patientPhone, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white70)),
                      ],
                    ]),
                    const Spacer(),
                    Row(children: [
                      _ContactBtn(Assets.iconsPhoneCall, AppColors.cLight, AppColors.cPrimary),
                      const SizedBox(width: 8),
                      _ContactBtn(Assets.iconsMessagesChat, const Color(0xFFE7F8EE), AppColors.green),
                    ]),
                  ]),
                ]),
              ),
            ),
            if (widget.appointment == null)
              SliverToBoxAdapter(
                child: _buildTabs(),
              ),
            if (_selectedTab == 0) ...[
              if (widget.appointment != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: AppCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('تفاصيل الموعد', style: AppTextStyles.label),
                          const SizedBox(height: 14),
                          InfoRow(icon: Icons.calendar_today_rounded, iconBg: AppColors.cLight, label: 'التاريخ', value: widget.appointment!.date),
                          InfoRow(icon: Icons.access_time_rounded, iconBg: AppColors.cLight, label: 'الوقت', value: widget.appointment!.time),
                          InfoRow(icon: Icons.person_rounded, iconBg: AppColors.cLight, label: 'الطبيب', value: widget.appointment!.doctor?.name ?? '—'),
                          InfoRow(icon: Icons.credit_card_rounded, iconBg: AppColors.cLight, label: 'رقم المرجع', value: widget.appointment!.bookingRef ?? '—', isLast: true),
                        ])),
                  ),
                ),
              if (isLoading && patientData == null)
                const SliverToBoxAdapter(child: _DetailCardShimmer())
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('معلومات المريض', style: AppTextStyles.label),
                      const SizedBox(height: 14),
                      InfoRow(icon: Icons.cake_rounded, iconBg: AppColors.pLight, label: 'تاريخ الميلاد', value: patientData?.birthDate ?? '—'),
                      InfoRow(icon: Icons.bloodtype_rounded, iconBg: AppColors.redLight, label: 'فصيلة الدم', value: patientData?.bloodType ?? '—'),
                      InfoRow(icon: Icons.history_rounded, iconBg: AppColors.cLight, label: 'الجنس', value: patientData?.gender == 'male' ? 'ذكر' : (patientData?.gender == 'female' ? 'أنثى' : '—')),
                      InfoRow(icon: Icons.medication_rounded, iconBg: AppColors.greenLight, label: 'الحساسية', value: patientData?.allergies ?? 'لا يوجد', isLast: true),
                    ])),
                  ),
                ),
              _buildActionButtons(patientName: patientName),
            ] else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: _PatientSummaryCard(summary: summary),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: _AppointmentsHistory(
                    appointments: patientAppointments,
                    isLoading: isLoading && patientAppointments.isEmpty,
                    onRefresh: _loadData, // Pass the reload function down
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ]);
        },
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.cPrimary.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              title: widget.appointment != null ? 'تفاصيل الموعد' : 'بيانات المريض',
              isActive: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          Expanded(
            child: _TabButton(
              title: 'السجل الطبي',
              isActive: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPicker(String label, Color color, bool isLoading) {
    return PopupMenuButton<ApptStatus>(
      initialValue: _status,
      offset: const Offset(0, 40),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 8,
      onSelected: (ApptStatus newStatus) {
        final apptId = widget.appointment?.id;
        if (apptId != null) {
          final statusStr = switch (newStatus) {
            ApptStatus.pending => 'pending',
            ApptStatus.confirmed => 'confirmed',
            ApptStatus.waiting => 'waiting',
            ApptStatus.done => 'completed',
            ApptStatus.cancelled => 'cancelled',
          };
          context.read<ClinicCubit>().updateAppointmentStatus(apptId, statusStr);
        }
      },
      itemBuilder: (context) => ApptStatus.values.map((status) {
        final (sLabel, sColor) = switch (status) {
          ApptStatus.pending => ('بانتظار التأكيد', AppColors.amber),
          ApptStatus.confirmed => ('مؤكد', AppColors.cPrimary),
          ApptStatus.waiting => ('بالعيادة الآن', const Color(0xFF7C3AED)),
          ApptStatus.done => ('تم بنجاح', AppColors.green),
          ApptStatus.cancelled => ('ملغي', AppColors.red),
        };
        return PopupMenuItem<ApptStatus>(
          value: status,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Expanded(child: Text(sLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: status == _status ? sColor : AppColors.pPrimary), textAlign: TextAlign.right)),
            const SizedBox(width: 8),
            Icon(Icons.circle, color: sColor, size: 12),
          ]),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(50), border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5)),
        child: Row(children: [
          if (isLoading) const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          else const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _buildActionButtons({String patientName = ''}) {
    final apptId = widget.appointment?.id;
    if (apptId == null) return const SliverToBoxAdapter(child: SizedBox.shrink());

    List<Widget> buttons = [];
    switch (_status) {
      case ApptStatus.pending:
        buttons = [
          _ActionBtn(' تأكيد الموعد', Icons.check_circle_outline_rounded, AppColors.green, AppColors.greenLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'confirmed')),
          _ActionBtn(' إلغاء الموعد', Icons.cancel_outlined, AppColors.red, AppColors.redLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'cancelled')),
        ];
        break;
      case ApptStatus.confirmed:
        buttons = [
          _ActionBtn(' بدء الانتظار', Icons.timer_outlined, AppColors.amber, AppColors.amberLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'waiting')),
          _ActionBtn(' إلغاء الموعد', Icons.cancel_outlined, AppColors.red, AppColors.redLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'cancelled')),
        ];
        break;
      case ApptStatus.waiting:
        buttons = [
          _ActionBtn(' إتمام الزيارة', Icons.task_alt_rounded, AppColors.green, AppColors.greenLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'completed')),
          _ActionBtn(' إلغاء الموعد', Icons.cancel_outlined, AppColors.red, AppColors.redLight,
            onTap: () => context.read<ClinicCubit>().updateAppointmentStatus(apptId, 'cancelled')),
        ];
        break;
      case ApptStatus.done:
        buttons = [
          _ActionBtn('إضافة سجل طبي', Icons.note_add_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<ClinicCubit>(),
                  child: AddMedicalRecordScreen(
                    patientId: widget.patientId,
                    patientName: patientName,
                    appointmentId: widget.appointment?.id,
                  ),
                ),
              ),
            );
            if (result == true && mounted) _loadData();
          }),
        ];
        break;
      default:
        return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      sliver: SliverToBoxAdapter(
        child: Wrap(spacing: 10, runSpacing: 10, children: buttons.map((b) => SizedBox(width: (MediaQuery.of(context).size.width - 42) / 2, child: b)).toList()),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PATIENT SUMMARY CARD
// ═══════════════════════════════════════════════════════════════════

class _PatientSummaryCard extends StatelessWidget {
  final Map<String, dynamic>? summary;
  const _PatientSummaryCard({this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary?['total_appointments'] ?? 0;
    final completed = summary?['completed'] ?? 0;
    final cancelled = summary?['cancelled'] ?? 0;
    final pending = total - completed - cancelled;

    if (summary == null) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[200]!,
        highlightColor: Colors.grey[50]!,
        child: AppCard(
          padding: EdgeInsets.zero,
          child: Row(children: List.generate(7, (i) => i.isEven ? Expanded(child: Container(height: 60, color: Colors.white)) : Container(width: 1, height: 40, color: Colors.white))),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Row(children: [
        _SummaryCell('$total', 'إجمالي المواعيد', AppColors.cPrimary),
        _SummaryDivider(),
        _SummaryCell('$pending', 'قادمة', AppColors.amber),
        _SummaryDivider(),
        _SummaryCell('$completed', 'مكتملة', AppColors.green),
        _SummaryDivider(),
        _SummaryCell('$cancelled', 'ملغاة', AppColors.red),
      ]),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  final String value, label;
  final Color color;
  const _SummaryCell(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(children: [
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.label.copyWith(fontSize: 10)),
        ]),
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 40, color: AppColors.border);
}

// ═══════════════════════════════════════════════════════════════════
// APPOINTMENTS HISTORY
// ═══════════════════════════════════════════════════════════════════

class _AppointmentsHistory extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final bool isLoading;
  final VoidCallback onRefresh; // Callback added[cite: 1]

  const _AppointmentsHistory({
    required this.appointments,
    required this.onRefresh, // Requirement[cite: 1]
    this.isLoading = false
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('سجل المواعيد', style: AppTextStyles.label.copyWith(color: AppColors.textSub)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(20)),
                      child: Text('${appointments.length} موعد', style: AppTextStyles.label.copyWith(color: AppColors.cPrimary, fontSize: 11)),
                    ),
                  ]),
            ),
            const Divider(height: 1),
            if (isLoading)
              const _HistoryShimmer()
            else if (appointments.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text('لا توجد مواعيد مسجلة', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textHint))),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: appointments.length,
                itemBuilder: (context, index) => _AppointmentTimelineItem(
                  appt: appointments[index],
                  isLast: index == appointments.length - 1,
                  onRefresh: onRefresh, // Passed down[cite: 1]
                ),
              ),
          ]),
    );
  }
}

class _AppointmentTimelineItem extends StatefulWidget {
  final AppointmentModel appt;
  final bool isLast;
  final VoidCallback onRefresh; // Callback added[cite: 1]

  const _AppointmentTimelineItem({
    required this.appt,
    required this.isLast,
    required this.onRefresh // Requirement[cite: 1]
  });

  @override
  State<_AppointmentTimelineItem> createState() => _AppointmentTimelineItemState();
}

class _AppointmentTimelineItemState extends State<_AppointmentTimelineItem> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animCtrl;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _expandAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.appt.status;
    final hasMedicalRecord = widget.appt.medicalRecord != null;

    final (statusLabel, dotColor) = switch (status) {
      'pending'   => ('بانتظار التأكيد', AppColors.amber),
      'confirmed' => ('مؤكد', AppColors.cPrimary),
      'waiting'   => ('بالعيادة الآن', const Color(0xFF7C3AED)),
      'completed' || 'done' => ('مكتمل', AppColors.green),
      'cancelled' => ('ملغي', AppColors.red),
      _           => ('غير معروف', AppColors.textHint),
    };

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            const SizedBox(height: 20),
            Container(
              width: 14, height: 14,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: dotColor, width: 3),
              ),
            ),
            if (!widget.isLast) Expanded(child: Container(width: 2, color: AppColors.border.withOpacity(0.5))),
          ]),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 16, 16),
            child: GestureDetector(
              onTap: () {
                if (hasMedicalRecord) {
                  setState(() => _isExpanded = !_isExpanded);
                  _isExpanded ? _animCtrl.forward() : _animCtrl.reverse();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _isExpanded ? Colors.white : AppColors.bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isExpanded ? dotColor.withOpacity(0.3) : AppColors.border,
                    width: _isExpanded ? 1.5 : 1,
                  ),
                  boxShadow: _isExpanded
                      ? [BoxShadow(color: dotColor.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))]
                      : [],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: dotColor.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                          child: Text(statusLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: dotColor)),
                        ),
                        const Spacer(),
                        if (hasMedicalRecord)
                          AnimatedRotation(
                            turns: _isExpanded ? 0.25 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(Icons.arrow_forward_ios_rounded, size: 12, color: dotColor),
                          ),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textHint),
                        const SizedBox(width: 6),
                        Text(widget.appt.date, style: AppTextStyles.bodySm),
                        const SizedBox(width: 16),
                        const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textHint),
                        const SizedBox(width: 6),
                        Text(widget.appt.time, style: AppTextStyles.bodySm),
                      ]),
                      if (widget.appt.doctor?.name != null) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.person_rounded, size: 14, color: AppColors.textHint),
                          const SizedBox(width: 6),
                          Text(widget.appt.doctor!.name, style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w700)),
                        ]),
                      ],

                      // Add Medical Record Button (Visible only if missing and done)[cite: 1]
                      if (!hasMedicalRecord && (status == 'completed' || status == 'done'))
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<ClinicCubit>(),
                                    child: AddMedicalRecordScreen(
                                      patientId: widget.appt.patientId ?? '',
                                      patientName: widget.appt.patient?.name ?? '',
                                      appointmentId: widget.appt.id,
                                    ),
                                  ),
                                ),
                              );
                              if (result == true) widget.onRefresh(); // Trigger parent reload[cite: 1]
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.cPrimary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.cPrimary.withOpacity(0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppColors.cPrimary),
                                  const SizedBox(width: 6),
                                  Text('إضافة سجل طبي للموعد',
                                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.cPrimary)),
                                ],
                              ),
                            ),
                          ),
                        ),

                      if (hasMedicalRecord)
                        SizeTransition(
                          sizeFactor: _expandAnim,
                          axisAlignment: -1,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Divider(height: 24),
                            Text('السجل الطبي للموعد', style: AppTextStyles.label.copyWith(fontSize: 12, color: AppColors.cPrimary)),
                            const SizedBox(height: 12),
                            _VisitInfoRow(icon: Icons.biotech_rounded, label: 'التشخيص', value: widget.appt.medicalRecord!.diagnosis ?? '—'),
                            const SizedBox(height: 10),
                            _VisitInfoRow(icon: Icons.medical_services_rounded, label: 'الإجراء', value: widget.appt.medicalRecord!.procedure ?? '—'),
                            const SizedBox(height: 10),
                            _VisitInfoRow(icon: Icons.medication_rounded, label: 'الأدوية', value: widget.appt.medicalRecord!.medicines ?? '—', isMedicine: true),
                            const Divider(height: 24),
                            Row(children: [
                              Text('💰 ${widget.appt.medicalRecord!.fee ?? 0} د.ك',
                                  style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w900, color: AppColors.text)),
                              const Spacer(),
                              Text('المتابعة: ${widget.appt.medicalRecord!.followUp ?? 'لا يوجد'}',
                                  style: AppTextStyles.caption.copyWith(color: AppColors.textHint)),
                            ]),
                          ]),
                        ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _VisitInfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final bool isMedicine;
  const _VisitInfoRow({required this.icon, required this.label, required this.value, this.isMedicine = false});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 14, color: AppColors.textHint), const SizedBox(width: 6), Text(label, style: AppTextStyles.caption)]),
      const SizedBox(height: 4),
      if (isMedicine) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(8)), child: Text(value, style: AppTextStyles.bodySm.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w700)))
      else Text(value, style: AppTextStyles.bodySm),
    ]);
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color, bg;
  final VoidCallback onTap;
  const _ActionBtn(this.label, this.icon, this.color, this.bg, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(50), border: Border.all(color: color.withOpacity(0.3))),
        child: Row(
mainAxisAlignment: MainAxisAlignment.center,
            children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700).copyWith(color: color)),
        ]),
      ),
    );
  }
}

class _ContactBtn extends StatelessWidget {
  final String iconPath;
  final Color bg, iconColor;
  const _ContactBtn(this.iconPath, this.bg, this.iconColor);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(child: Image.asset(iconPath, width: 17, height: 17)),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.cPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : AppColors.textSub,
            ),
          ),
        ),
      ),
    );
  }
}
class _DetailCardShimmer extends StatelessWidget {
  const _DetailCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 100, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 18),
              ...List.generate(4, (index) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  Container(width: 24, height: 24, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Container(width: 60, height: 10, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                  const Spacer(),
                  Container(width: 80, height: 10, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                ]),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryShimmer extends StatelessWidget {
  const _HistoryShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[50]!,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(children: [
            Container(width: 14, height: 14, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            const SizedBox(width: 16),
            Expanded(child: Container(height: 80, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)))),
          ]),
        ),
      ),
    );
  }
}
