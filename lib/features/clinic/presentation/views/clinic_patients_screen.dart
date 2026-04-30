import 'package:flutter/material.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/appointment_model.dart';
import '../cubits/clinic_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../data/models/patient_model.dart';
import '../../../../data/models/medical_record_model.dart';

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

          // Search filtering
          final filtered = patients.where((p) {
            if (_ctrl.text.isEmpty) return true;
            return p.name.contains(_ctrl.text) || p.phone.contains(_ctrl.text);
          }).toList();

          return Column(children: [
            // ── Blue header ──────────────────────────────────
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
                Row(children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.2), width: 1.5),
                      ),
                      child: Row(children: [
                        const Icon(Icons.search_rounded,
                            color: Colors.white70, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                            child: TextField(
                          controller: _ctrl,
                          style: const TextStyle(
                              fontFamily: 'Cairo', color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'ابحث بالاسم أو رقم الجوال...',
                            hintStyle: TextStyle(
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
                                  size: 16, color: Colors.white70)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.filter_list_rounded,
                        color: Colors.white),
                  ),
                ]),
              ]),
            ),

            // ── Patients List ────────────────────────────────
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
          final patientData = (state is ClinicLoaded) ? state.patientDetails : null;
          final medicalRecords = (state is ClinicLoaded) ? state.patientMedicalRecords ?? <MedicalRecordModel>[] : <MedicalRecordModel>[];
          final patientAppointments = (state is ClinicLoaded) ? state.patientAppointments ?? <AppointmentModel>[] : <AppointmentModel>[];
          final summary = (state is ClinicLoaded) ? state.patientSummary : null;
          final isLoading = state is ClinicLoading;

          final String patientName = patientData?.name ?? widget.appointment?.patient?.name ?? 'جاري التحميل...';
          final String patientPhone = patientData?.phone ?? widget.appointment?.patient?.phone ?? '...';

          return CustomScrollView(physics: const ClampingScrollPhysics(), slivers: [
            // ── Blue hero ────────────────────────────────────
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
                      Text(patientName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text(patientPhone, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white70)),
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

            // ── Appointment Info ──────────────────────────────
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

            // ── Patient Profile Info ──────────────────────────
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

            // ── Patient Summary Stats ─────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _PatientSummaryCard(summary: summary),
              ),
            ),

            // ── Appointments History ──────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _AppointmentsHistory(
                  appointments: patientAppointments,
                  isLoading: isLoading && patientAppointments.isEmpty,
                ),
              ),
            ),

            // ── Dynamic Action buttons ───────────────────────
            _buildActionButtons(),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ]);
        },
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
      onSelected: (ApptStatus newStatus) => setState(() => _status = newStatus),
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

  Widget _buildActionButtons() {
    List<Widget> buttons = [];
    switch (_status) {
      case ApptStatus.pending:
        buttons = [
          _ActionBtn('قبول الموعد', Icons.check_box_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () => setState(() => _status = ApptStatus.confirmed)),
          _ActionBtn('تذكير المريض', Icons.notification_important_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إعادة جدولة', Icons.calendar_month_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('رفض الطلب', Icons.block_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.confirmed:
        buttons = [
          _ActionBtn('وصل للعيادة', Icons.directions_walk_rounded, const Color(0xFF7C3AED), const Color(0xFFF3F0FF), onTap: () => setState(() => _status = ApptStatus.waiting)),
          _ActionBtn('تذكير قبل الموعد', Icons.phone_in_talk_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إعادة جدولة', Icons.calendar_month_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('إلغاء الموعد', Icons.close_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.waiting:
        buttons = [
          _ActionBtn('إتمام الموعد', Icons.check_circle_rounded, AppColors.green, AppColors.greenLight, onTap: () => setState(() => _status = ApptStatus.done)),
          _ActionBtn('تأجيل — ازدحام', Icons.hourglass_top_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إلغاء الموعد', Icons.close_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.done:
        buttons = [
          _ActionBtn('حجز موعد متابعة', Icons.event_repeat_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('طلب تقييم', Icons.star_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إضافة سجل طبي', Icons.note_add_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () {}),
        ];
        break;
      case ApptStatus.cancelled:
        buttons = [
          _ActionBtn('إعادة تفعيل الموعد', Icons.refresh_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () => setState(() => _status = ApptStatus.pending)),
          _ActionBtn('استرداد 5.000 د.ك', Icons.payments_rounded, AppColors.green, AppColors.greenLight, onTap: () {}),
        ];
        break;
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      sliver: SliverToBoxAdapter(
        child: Wrap(spacing: 10, runSpacing: 10, children: buttons),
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
  const _AppointmentsHistory({required this.appointments, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            const Spacer(),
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
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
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
            ),
          ),
      ]),
    );
  }
}

class _AppointmentTimelineItem extends StatelessWidget {
  final AppointmentModel appt;
  final bool isLast;
  const _AppointmentTimelineItem({required this.appt, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final status = appt.status;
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
        // Timeline column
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
            if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
          ]),
        ),
        // Card
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Status & booking ref
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: dotColor.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                    child: Text(statusLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: dotColor)),
                  ),
                  const Spacer(),
                  Text(appt.bookingRef ?? '', style: AppTextStyles.caption.copyWith(color: AppColors.textHint)),
                ]),
                const SizedBox(height: 10),
                // Date & time
                Row(children: [
                  const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Text(appt.date, style: AppTextStyles.bodySm),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Text(appt.time, style: AppTextStyles.bodySm),
                ]),
                // Doctor
                if (appt.doctor?.name != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.person_rounded, size: 14, color: AppColors.textHint),
                    const SizedBox(width: 6),
                    Text(appt.doctor!.name, style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w700)),
                    if (appt.doctor?.specialty?.name != null) ...[
                      const SizedBox(width: 6),
                      Text('• ${appt.doctor!.specialty!.name}', style: AppTextStyles.caption),
                    ],
                  ]),
                ],
                // Notes
                if (appt.notes != null && appt.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.notes_rounded, size: 14, color: AppColors.textHint),
                    const SizedBox(width: 6),
                    Expanded(child: Text(appt.notes!, style: AppTextStyles.caption.copyWith(height: 1.5))),
                  ]),
                ],
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// LEGACY VISIT HISTORY (medical records)
// ═══════════════════════════════════════════════════════════════════

class _VisitHistory extends StatelessWidget {

  final List<MedicalRecordModel> records;
  final Map<String, dynamic>? summary;

  const _VisitHistory({required this.records, this.summary});

  @override
  Widget build(BuildContext context) {
    final int totalVisits = summary?['total_visits'] ?? 0;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [
              const Spacer(),
              Text('سجل الزيارات', style: AppTextStyles.label.copyWith(color: AppColors.textSub)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(20)),
                child: Text('$totalVisits زيارات', style: AppTextStyles.label.copyWith(color: AppColors.cPrimary, fontSize: 11)),
              ),
            ]),
          ),
          const Divider(height: 1),
          if (records.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('لا يوجد سجل زيارات سابقة', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textHint))))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: records.length,
              itemBuilder: (context, index) => _VisitTimelineItem(record: records[index], isLast: index == records.length - 1),
            ),
        ],
      ),
    );
  }
}

class _VisitTimelineItem extends StatelessWidget {
  final MedicalRecordModel record;
  final bool isLast;
  const _VisitTimelineItem({required this.record, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final visitType = record.visitType ?? 'كشف';
    final Color dotColor = switch (visitType) {
      'كشف' => AppColors.cPrimary,
      'متابعة' => AppColors.green,
      'إجراء' => AppColors.amber,
      _ => AppColors.cPrimary,
    };

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            const SizedBox(height: 16),
            Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: dotColor, width: 3))),
            if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 0, 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(record.date ?? '', style: AppTextStyles.caption.copyWith(color: AppColors.textHint)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: dotColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text(visitType, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: dotColor)),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(record.diagnosis ?? 'لا يوجد تشخيص', style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('💰 ${record.fee ?? 0} د.ك', style: AppTextStyles.label.copyWith(color: AppColors.textHint, fontSize: 12)),
                if (record.procedure != null && record.procedure!.isNotEmpty) ...[const Divider(height: 24), _VisitInfoRow(icon: Icons.settings_rounded, label: 'الإجراء', value: record.procedure!)],
                if (record.medicines != null && record.medicines!.isNotEmpty) ...[const SizedBox(height: 8), _VisitInfoRow(icon: Icons.medication_rounded, label: 'الأدوية', value: record.medicines!, isMedicine: true)],
                if (record.notes != null && record.notes!.isNotEmpty) ...[const SizedBox(height: 8), _VisitInfoRow(icon: Icons.edit_note_rounded, label: 'الملاحظات', value: record.notes!)],
                if (record.followUp != null && record.followUp!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.event_repeat_rounded, size: 14, color: AppColors.textHint),
                    const SizedBox(width: 6),
                    Text('المتابعة:', style: AppTextStyles.caption),
                    const SizedBox(width: 4),
                    Text(record.followUp!, style: AppTextStyles.caption.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w700)),
                  ]),
                ],
              ]),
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
        child: Row(mainAxisSize: MainAxisSize.min, children: [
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