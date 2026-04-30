import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';
import '../cubits/clinic_cubit.dart';
import '../../../../data/models/clinic_home_model.dart';
import '../../../../data/models/appointment_model.dart';

class ClinicDashboardScreen extends StatefulWidget {
  const ClinicDashboardScreen({super.key});

  @override
  State<ClinicDashboardScreen> createState() => _ClinicDashboardScreenState();
}

class _ClinicDashboardScreenState extends State<ClinicDashboardScreen> {
  ClinicLoaded? _lastLoadedData;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId != null && mounted) {
      context.read<ClinicCubit>().fetchClinicHome(clinicId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<ClinicCubit, ClinicState>(
        listener: (context, state) {
          if (state is ClinicLoaded) {
            _lastLoadedData = state;
          }
          if (state is ClinicError &&
              (state.homeData != null || _lastLoadedData?.homeData != null)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message,
                      style: const TextStyle(fontFamily: 'Cairo'))),
            );
          }
        },
        builder: (context, state) {
          final homeData = (state is ClinicLoaded ? state.homeData : null) ??
              (state is ClinicLoading ? state.homeData : null) ??
              (state is ClinicError ? state.homeData : null) ??
              _lastLoadedData?.homeData;

          if (state is ClinicLoading && homeData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ClinicError && homeData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message,
                      style: const TextStyle(fontFamily: 'Cairo')),
                  const SizedBox(height: 16),
                  ElevatedButton(
                      onPressed: _loadData, child: const Text('إعادة المحاولة')),
                ],
              ),
            );
          }

          if (homeData == null) {
            return const Center(child: Text('لا توجد بيانات متاحة'));
          }

          final clinic = homeData.clinic;
          final stats = homeData.stats;
          final appointments = homeData.upcomingAppointments;

          return RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(slivers: [
              // ── Blue header ─────────────────────────────────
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
                      right: 20,
                      left: 20,
                      bottom: 22),
                  child: Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(clinic.name,
                              style: GoogleFonts.cairo(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          Text('الأحد، 6 أبريل 2026',
                              style: GoogleFonts.cairo(
                                  fontSize: 13, color: Colors.white70)),
                        ])),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.clinicNotifications),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.3), width: 1.5)),
                        child: Center(
                          child: Image.asset(Assets.iconsNotificationBell,
                              width: 20, height: 20),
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
                    _StatCard(stats.todayTotal.toString(), 'اليوم', AppColors.cPrimary),
                    const SizedBox(width: 10),
                    _StatCard(stats.completed.toString(), 'تم', AppColors.green),
                    const SizedBox(width: 10),
                    _StatCard(stats.pending.toString(), 'منتظر', AppColors.amber),
                    const SizedBox(width: 10),
                    _StatCard(stats.cancelled.toString(), 'إلغاء', AppColors.red),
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
                        Text('${stats.completed} / ${stats.todayTotal}',
                            style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.cPrimary,
                                fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: LinearProgressIndicator(
                          value: stats.todayTotal > 0 ? stats.completed / stats.todayTotal : 0,
                          minHeight: 8,
                          backgroundColor: AppColors.cLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.cPrimary),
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
                      onTap: () => Navigator.pushNamed(context, Routes.clinicSchedule),
                      child: Text('عرض الكل',
                          style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.cPrimary,
                              fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ),
              ),
              if (appointments.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: Text('لا توجد مواعيد قادمة')),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final a = appointments[i];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                            16, 0, 16, i < appointments.length - 1 ? 10 : 24),
                        child: _ClinicApptCard(
                          appointment: a,
                          onTap: () => Navigator.pushNamed(
                              context, Routes.clinicPatientDetail,
                              arguments: {
                                'patientId': a.patient?.id ?? '',
                                'status': a.status,
                                'appointment': a,
                              }),
                        ),
                      );
                    },
                    childCount: appointments.length,
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number, label;
  final Color color;
  const _StatCard(this.number, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(children: [
        Text(number,
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.label),
      ]),
    ));
  }
}

class _ClinicApptCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onTap;
  const _ClinicApptCard({required this.appointment, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        // Time badge
        Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
              color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(appointment.time,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cPrimary)),
            const Text('م',
                style: TextStyle(
                    fontFamily: 'Cairo', fontSize: 10, color: AppColors.cPrimary)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(appointment.patient?.name ?? 'مريض غير معروف',
                  style: AppTextStyles.bodyMd),
              const SizedBox(height: 2),
              Text(appointment.doctor?.name ?? 'طبيب غير معروف',
                  style: AppTextStyles.caption),
            ])),
        _ClinicStatusBadge(status: appointment.status),
        const SizedBox(width: 8),
        const Icon(Icons.arrow_forward_ios_rounded,
            size: 13, color: AppColors.textHint),
      ]),
    );
  }
}

// ── Clinic appointment status badge ──────────────────────────────────────

class _ClinicStatusBadge extends StatelessWidget {
  final String status;
  const _ClinicStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status.toLowerCase()) {
      'confirmed' || 'مؤكد' => ('مؤكد', AppColors.cLight, AppColors.cPrimary),
      'pending' || 'منتظر' => ('منتظر', AppColors.amberLight, AppColors.amber),
      'waiting' || 'بالعيادة' =>
        ('بالعيادة', const Color(0xFFF3F0FF), const Color(0xFF7C3AED)),
      'completed' || 'done' || 'تم' =>
        ('تم ✓', AppColors.greenLight, AppColors.green),
      'cancelled' || 'ملغي' => ('ملغي', AppColors.redLight, AppColors.red),
      _ => (status, AppColors.cLight, AppColors.cPrimary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg)),
    );
  }
}
