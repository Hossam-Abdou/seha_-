import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

import '../../../../data/models/appointment_model.dart';
import '../cubits/patient_cubit.dart';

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
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null && mounted) {
      await context.read<PatientCubit>().fetchAppointments(userId);
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<PatientCubit, PatientState>(
        builder: (context, state) {
          final loadedState = state is PatientLoaded ? state : null;
          final allAppointments = loadedState?.appointments ?? [];
          final isLoading = state is PatientLoading || (loadedState?.isAppointmentsLoading ?? false);

          final upcoming = allAppointments.where((a) => 
            a.status == 'pending' || a.status == 'confirmed' || a.status == 'waiting'
          ).toList();
          
          final previous = allAppointments.where((a) => 
            a.status == 'completed' || a.status == 'done'
          ).toList();
          
          final cancelled = allAppointments.where((a) => 
            a.status == 'cancelled'
          ).toList();

          return Column(children: [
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
                    tabs: [
                      Tab(text: 'القادمة (${upcoming.length})'),
                      Tab(text: 'السابقة (${previous.length})'),
                      Tab(text: 'الملغاة (${cancelled.length})'),
                    ],
                  ),
                ]),
              ),
              Expanded(
                child: isLoading && allAppointments.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(controller: _tab, children: [
                      RefreshIndicator(onRefresh: _loadData, child: _AppointmentsList(appointments: upcoming, emptyMsg: 'لا توجد مواعيد قادمة')),
                      RefreshIndicator(onRefresh: _loadData, child: _AppointmentsList(appointments: previous, emptyMsg: 'لا توجد مواعيد سابقة')),
                      RefreshIndicator(onRefresh: _loadData, child: _AppointmentsList(appointments: cancelled, emptyMsg: 'لا توجد مواعيد ملغاة')),
                    ]),
              ),
            ]);
        },
      ),
    );
  }
}

class _AppointmentsList extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final String emptyMsg;
  const _AppointmentsList({required this.appointments, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Center(child: Column(children: [
            Image.asset(Assets.iconsDocumentFile, width: 64, color: AppColors.textHint.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(emptyMsg, style: GoogleFonts.cairo(color: AppColors.textHint, fontSize: 15)),
          ])),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: appointments.length,
      itemBuilder: (_, i) {
        final a = appointments[i];
        final status = ApptStatusX.fromString(a.status);
        final doctorName = a.doctor?.name ?? 'طبيب';
        final specName = a.doctor?.specialty?.name ?? '';
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            onTap: () => Navigator.pushNamed(context, Routes.appointmentDetails, arguments: a.id),
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              Row(children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(15)),
                  child: Center(
                    child: Image.asset(Assets.iconsClinicHospital, width: 26, height: 26),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.clinic?.name??'', style: AppTextStyles.bodyMd.copyWith(fontSize: 15)),
                  const SizedBox(height: 3),
                  Text('$doctorName • $specName • ${a.visitType ?? ""}', style: AppTextStyles.caption),
                ])),
                StatusBadge(status: status),
              ]),
              const Divider(height: 24, color: AppColors.border),
              Row(children: [
                _MetaItem(Assets.iconsPatientNavAppointments, a.date),
                const SizedBox(width: 14),
                _MetaItem(Assets.iconsTimeClock, a.time),
                const SizedBox(width: 14),
                _MetaItem(Assets.iconsLocationPin, a.clinic?.location??'---'),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                if (status == ApptStatus.pending || status == ApptStatus.confirmed)
                  Expanded(child: _ActionBtn(label: 'إلغاء الحجز', bg: AppColors.redLight, color: AppColors.red)),
                const SizedBox(width: 10),
                Expanded(child: _ActionBtn(label: 'التفاصيل', bg: AppColors.pLight, color: AppColors.pPrimary, onTap: () => Navigator.pushNamed(context, Routes.appointmentDetails, arguments: a.id))),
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

class AppointmentDetailsScreen extends StatefulWidget {
  final String appointmentId;
  const AppointmentDetailsScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailsScreen> createState() => _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails({bool forceRefresh = false}) async {
    await context.read<PatientCubit>().fetchAppointmentDetails(widget.appointmentId, forceRefresh: forceRefresh);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientCubit, PatientState>(
      listener: (context, state) {
        if (state is PatientActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.pPrimary),
          );
          if (state.message.contains('إلغاء')) {
            Navigator.pop(context);
          } else {
            _loadDetails(forceRefresh: true);
          }
        }
      },
      builder: (context, state) {
        final loadedState = state is PatientLoaded ? state : null;
        final isLoading = state is PatientLoading || (loadedState?.isApptDetailLoading ?? false);
        final appointment = loadedState?.selectedAppointment;

        if (isLoading && appointment == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (appointment == null) {
          return Scaffold(
            appBar: AppBar(leading: GhostBackButton(onTap: () => Navigator.pop(context))),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('الموعد غير موجود'),
                  const SizedBox(height: 16),
                  AppButton(label: 'إعادة المحاولة', onTap: () => _loadDetails(forceRefresh: true)),
                ],
              ),
            ),
          );
        }

        final doctor = appointment.doctor;
        final clinic = appointment.clinic;
        final status = ApptStatusX.fromString(appointment.status);

        final (statusIcon, statusIconBg) = switch (status) {
          ApptStatus.done => (Assets.iconsCheckmarkDone, AppColors.greenLight),
          ApptStatus.confirmed => (Assets.iconsCheckmarkDone, AppColors.cLight),
          ApptStatus.pending => (Assets.pending, AppColors.amberLight),
          ApptStatus.waiting => (Assets.iconsWait,  Colors.transparent),
          ApptStatus.cancelled => (Assets.cancel, AppColors.redLight),
        };

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: RefreshIndicator(
            onRefresh: () => _loadDetails(forceRefresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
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
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                          Text(appointment.clinic?.name ?? 'العيادة الطبية', style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                          Text('${doctor?.specialty?.name ?? clinic?.specialty?.name ?? ""} • ${appointment.clinic?.location}', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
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
                          decoration: BoxDecoration(color: statusIconBg, borderRadius: BorderRadius.circular(12)),
                          child: Center(
                            child: Image.asset(statusIcon, width: 20, height: 20),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('حالة الموعد', style: AppTextStyles.label),
                          const SizedBox(height: 2),

                          StatusBadge(status: status),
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
                        InfoRow(icon: Icons.person_rounded,          iconBg: AppColors.pLight,   label: 'الطبيب',   value: doctor?.name ?? '—'),
                        InfoRow(icon: Icons.medical_services_rounded,iconBg: AppColors.pLight,   label: 'التخصص',   value: doctor?.specialty?.name ?? clinic?.specialty?.name ?? '—'),
                        InfoRow(icon: Icons.category_rounded,        iconBg: AppColors.pLight,   label: 'نوع الزيارة', value: appointment.visitType ?? '—'),
                        InfoRow(icon: Icons.calendar_today_rounded,  iconBg: AppColors.pLight,   label: 'التاريخ',  value: appointment.date),
                        InfoRow(icon: Icons.access_time_rounded,     iconBg: AppColors.pLight,   label: 'الوقت',    value: appointment.time),
                        InfoRow(icon: Icons.location_on_rounded,     iconBg: AppColors.pLight,   label: 'الموقع',   value: clinic?.location ?? 'الكويت، شارع الخليج', isLast: true),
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
                        InfoRow(icon: Icons.credit_card_rounded,  iconBg: AppColors.pLight,   label: 'رسوم الضمان',value: appointment.clinic?.price != null ? '${appointment.clinic!.price!.toStringAsFixed(3)} د.ك' : '— د.ك'),
                        InfoRow(icon: Icons.tag_rounded,           iconBg: AppColors.pLight,   label: 'رقم الحجز', value: appointment.bookingRef ?? '#MW-2026-0847'),
                        // InfoRow(icon: Icons.check_circle_rounded,  iconBg: AppColors.greenLight,label: 'الدفع',     value: 'تم الدفع ✓', isLast: true),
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

                if (status == ApptStatus.pending || status == ApptStatus.confirmed)
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: AppButton(
                        label: '❌ إلغاء الموعد', 
                        bg: AppColors.redLight, 
                        textColor: AppColors.red,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('إلغاء الموعد', style: AppTextStyles.h4, textAlign: TextAlign.right),
                              content: Text('هل أنت متأكد من رغبتك في إلغاء هذا الموعد؟', style: AppTextStyles.body, textAlign: TextAlign.right),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text('تراجع', style: AppTextStyles.label.copyWith(color: AppColors.textSub)),
                                ),
                                AppButton(
                                  label: 'تأكيد الإلغاء',
                                  bg: AppColors.red,
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.read<PatientCubit>().updateAppointmentStatus(appointment.id, 'cancelled');
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
