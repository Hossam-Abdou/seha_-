import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

// Cubits and Models
import '../../../../data/models/appointment_model.dart';
import '../cubits/patient_cubit.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    // Ensure this key matches exactly what you used in AuthCubit
    final userId = prefs.getString('user_id');

    if (userId != null && userId.isNotEmpty && mounted) {
      print('Home Screen fetching data for ID: $userId');
      context.read<PatientCubit>().fetchHomeData(userId);
    } else {
      // If no ID is found, redirect to login or show an error
      print('No User ID found in storage');
      // Optional: Navigator.pushReplacementNamed(context, Routes.login);
    }
  }
  // Future<void> _loadData() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final userId = prefs.getString('user_id') ?? 'd271c3ea-2d9e-4796-9965-4b19460e0470';
  //
  //   if (userId.isNotEmpty && mounted) {
  //     context.read<PatientCubit>().fetchHomeData(userId);
  //   }
  // }

  // Fallback icons for specialties if API doesn't provide them
  String _getSpecialtyIcon(String name) {
    if (name.contains('أسنان')) return Assets.iconsDentalDentistry;
    if (name.contains('عيون')) return Assets.iconsEyesOphthalmology;
    if (name.contains('قلب')) return Assets.iconsHeartCardiology;
    if (name.contains('عظام')) return Assets.iconsBonesOrthopedics;
    if (name.contains('أعصاب')) return Assets.iconsBrainNeurology;
    if (name.contains('أطفال')) return Assets.iconsPediatricsChildren;
    return Assets.iconsGeneralMedicine;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<PatientCubit, PatientState>(
        builder: (context, state) {
          if (state is PatientLoading || state is PatientInitial) {
            return const Center(child: CircularProgressIndicator(color: AppColors.pPrimary));
          } else if (state is PatientError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message, style: AppTextStyles.body, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  AppButton(label: 'إعادة المحاولة', onTap: _loadData),
                ],
              ),
            );
          }

          final loadedState = state as PatientLoaded;
          final profile = loadedState.profile;
          final specialties = loadedState.specialties;
          final clinics = loadedState.clinics;
          
          if (profile == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.pPrimary));
          }

          // Read from the dedicated upcoming field — this is always populated
          // from getPatientHome() and is never overwritten by fetchAppointments().
          final upcomingAppointments = loadedState.upcomingAppointments ?? [];

          return RefreshIndicator(
            onRefresh: _loadData,
            color: AppColors.pPrimary,
            child: CustomScrollView(
              slivers: [
                // ── Gradient header ──────────────────────────────
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(gradient: AppColors.patientGradient),
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 8,
                      right: 20, left: 20, bottom: 40,
                    ),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('صباح الخير،', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                        Text('${profile.name} 👋', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                      ])),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, Routes.patientNotifications),
                        child: Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                          ),
                          child: Center(
                            child: Image.asset(Assets.iconsNotificationBell, width: 20, height: 20),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),

                // ── Floating search bar ──────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: GestureDetector(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          boxShadow: AppColors.cardShadowLg,
                        ),
                        child: Row(children: [
                          Image.asset(Assets.iconsPatientNavSearch, width: 20, height: 20),
                          const SizedBox(width: 10),
                          Text('ابحث عن عيادة أو تخصص...', style: AppTextStyles.bodySm),
                        ]),
                      ),
                    ),
                  ),
                ),

                // ── Upcoming appointment banners ──────────────────
                if (upcomingAppointments.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Text('مواعيدك القادمة', style: AppTextStyles.h4),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 110,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: upcomingAppointments.length,
                        itemBuilder: (context, index) {
                          final appt = upcomingAppointments[index];
                          return Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.85,
                              child: _UpcomingApptCard(appt: appt),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],

                // ── Specialties scroll ───────────────────────────
                if (specialties != null && specialties.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionRow(
                      title: 'التخصصات',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 96,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: specialties.length,
                        itemBuilder: (_, i) {
                          final spec = specialties[i];
                          final iconPath = _getSpecialtyIcon(spec.name);
                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, Routes.specialtyScreen, arguments: {
                                'name': spec.name,
                                'id': spec.id,
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(left: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Image.asset(iconPath, width: 26, height: 26),
                                const SizedBox(height: 6),
                                Text(spec.name, style: AppTextStyles.label.copyWith(
                                  color: AppColors.textSub, fontSize: 11,
                                )),
                              ]),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],

              // ── Nearby clinics ───────────────────────────────
              if (clinics != null && clinics.isNotEmpty) ...[
                SliverToBoxAdapter(child: SectionRow(title: 'عيادات مقترحة',)),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final c = clinics[i];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, i < clinics.length - 1 ? 12 : 24),
                        child: _ClinicCardPng(
                          iconPath: Assets.iconsClinicHospital, 
                          iconBg: const Color(0xFFE6F7F5),
                          name: c.name, 
                          spec: c.specialty?.name ?? 'غير محدد', 
                          rating: c.rating ?? 0.0,
                          distance: '1.2 كم', // Mocked distance
                          duration: '15 د', // Mocked duration
                          availableToday: c.isAvailable ?? false,
                          onTap: () async {
                            if (_isNavigating) return;
                            _isNavigating = true;
                            await Navigator.pushNamed(context, Routes.clinicDetails, arguments: c.id);
                            _isNavigating = false;
                          },
                        ),
                      );
                    },
                    childCount: clinics.length,
                  ),
                ),
              ],
              
              if (clinics != null && clinics.isEmpty)
                 const SliverToBoxAdapter(
                   child: Padding(
                     padding: EdgeInsets.all(40),
                     child: Center(child: Text('لا توجد عيادات متاحة حالياً', style: TextStyle(fontFamily: 'Cairo'))),
                   ),
                 ),
            ],)
                   );
        },
      ),
    );
  }
}

// ── Clinic card with PNG icon ─────────────────────────────────────────────

class _ClinicCardPng extends StatelessWidget {
  final String iconPath;
  final Color iconBg;
  final String name, spec, distance, duration;
  final double rating;
  final bool availableToday;
  final VoidCallback? onTap;

  const _ClinicCardPng({
    required this.iconPath, required this.iconBg, required this.name,
    required this.spec, required this.rating, required this.distance,
    required this.duration, this.availableToday = false, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Row(children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(16)),
            child: Center(
              child: Image.asset(iconPath, width: 28, height: 28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: AppTextStyles.bodyMd.copyWith(fontSize: 15)),
            const SizedBox(height: 3),
            Text(spec, style: AppTextStyles.caption),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.amberLight, borderRadius: BorderRadius.circular(AppRadius.full)),
            child: Text('⭐ $rating', style: AppTextStyles.label.copyWith(color: AppColors.amber, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _MetaBadgePng(iconPath: Assets.iconsLocationPin, label: distance),
          const SizedBox(width: 8),
          _MetaBadgePng(iconPath: Assets.iconsTimeClock, label: duration),
          const Spacer(),
          if (availableToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(AppRadius.full)),
              child: Text('متاح اليوم', style: AppTextStyles.label.copyWith(color: AppColors.pPrimary, fontSize: 11)),
            ),
        ]),
      ]),
    );
  }
}

class _MetaBadgePng extends StatelessWidget {
  final String iconPath;
  final String label;
  const _MetaBadgePng({required this.iconPath, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(iconPath, width: 12, height: 12),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.label.copyWith(color: AppColors.textSub, fontSize: 11)),
      ]),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: AppTextStyles.caption.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _UpcomingApptCard extends StatelessWidget {
  final AppointmentModel appt;
  const _UpcomingApptCard({required this.appt});

  String _getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending': return 'قيد الانتظار';
      case 'confirmed': return 'مؤكد';
      case 'completed': return 'مكتمل';
      case 'cancelled': return 'ملغي';
      default: return status ?? 'غير محدد';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending': return AppColors.amber;
      case 'confirmed': return AppColors.pPrimary;
      case 'completed': return AppColors.green;
      case 'cancelled': return AppColors.red;
      default: return Colors.white70;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, Routes.appointmentDetails, arguments: appt.id);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D6E6E), Color(0xFF13C4A3)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Image.asset(Assets.iconsPatientNavAppointments, width: 20, height: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Row(
              children: [
                Expanded(
                  child: Text('${appt.date} • ${appt.visitType ?? "موعد"}',
                      style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(appt.status).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _getStatusColor(appt.status).withOpacity(0.5)),
                  ),
                  child: Text(_getStatusLabel(appt.status), style: GoogleFonts.cairo(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            Text('${appt.time} • ${appt.doctor?.name ?? "طبيب"}', 
                style: GoogleFonts.cairo(fontSize: 11, color: Colors.white70),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: Colors.white.withOpacity(0.35)),
            ),
            child: Text('تفاصيل', style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ]),
      ),
    );
  }
}
