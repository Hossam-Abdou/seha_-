import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../model/appointment_model.dart';
import 'package:untitled7/generated/assets.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _selectedSpec = 0;

  // (iconAsset, arabicLabel)
  static const _specs = [
    (Assets.iconsDentalDentistry,    'أسنان'),
    (Assets.iconsEyesOphthalmology,  'عيون'),
    (Assets.iconsHeartCardiology,    'قلب'),
    (Assets.iconsBonesOrthopedics,   'عظام'),
    (Assets.iconsBrainNeurology,     'أعصاب'),
    (Assets.iconsPediatricsChildren, 'أطفال'),
    (Assets.iconsGeneralMedicine,    'عام'),
  ];

  static const _clinics = [
    _ClinicData(Assets.iconsClinicHospital,   Color(0xFFE6F7F5), 'عيادة الشفاء التخصصية', 'أسنان • السالمية',   4.8, '1.2 كم', '15 د', true),
    _ClinicData(Assets.iconsHeartCardiology,  Color(0xFFEFF6FF), 'مركز الخليج للقلب',     'قلب وأوعية • حولي', 4.9, '3.5 كم', '30 د', true),
    _ClinicData(Assets.iconsEyesOphthalmology,Color(0xFFFEF2F2), 'عيادة النور للعيون',    'عيون • الجابرية',   4.7, '5.1 كم', '45 د', false),
  ];

  @override
  Widget build(BuildContext context) {
    // add this field to _PatientHomeScreenState
    final _upcomingAppointment = const AppointmentModel(
      id:             'appt-001',
      clinicName:     'عيادة الشفاء التخصصية',
      doctorName:     'د. سالم العتيبي',
      specialty:      'أسنان تجميلية',
      date:           'الأحد 6 أبريل',
      time:           '10:00 ص',
      location:       'السالمية، الكويت',
      status:         'confirmed',
      price:          5.000,
      clinicIconPath: Assets.iconsClinicHospital,
      iconBg:         Color(0xFFE6F7F5),
      bookingRef:     '#MW-2026-0001',
    );


    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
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
                  Text('حسام عبده 👋', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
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

          // ── Upcoming appointment banner ──────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context, Routes.appointmentDetails,
                  arguments: _upcomingAppointment,  // ← object, not string
                ),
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
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Image.asset(Assets.iconsPatientNavAppointments, width: 22, height: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('موعدك القادم', style: GoogleFonts.cairo(fontSize: 12, color: Colors.white70)),
                      Text('د. سالم العتيبي — الغد', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                      Text('10:00 ص • عيادة الشفاء', style: GoogleFonts.cairo(fontSize: 12, color: Colors.white70)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: Colors.white.withOpacity(0.35)),
                      ),
                      child: Text('تفاصيل', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                  ]),
                ),
              ),
            ),
          ),

          // ── Specialties scroll ───────────────────────────
          SliverToBoxAdapter(
            child: SectionRow(
              title: 'التخصصات',
              actionLabel: 'عرض الكل',
              onAction: () => Navigator.pushNamed(context, Routes.specialtyScreen, arguments: ''),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 96,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _specs.length,
                itemBuilder: (_, i) {
                  final (iconPath, name) = _specs[i];
                  final isActive = _selectedSpec == i;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedSpec = i);
                      Navigator.pushNamed(context, Routes.specialtyScreen, arguments: name);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(left: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.pPrimary : AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isActive ? AppColors.pPrimary : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Image.asset(iconPath, width: 26, height: 26),
                        const SizedBox(height: 6),
                        Text(name, style: AppTextStyles.label.copyWith(
                          color: isActive ? Colors.white : AppColors.textSub, fontSize: 11,
                        )),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Nearby clinics ───────────────────────────────
          SliverToBoxAdapter(child: SectionRow(title: 'عيادات قريبة', actionLabel: 'عرض الكل')),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final c = _clinics[i];
                return Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, i < _clinics.length - 1 ? 12 : 24),
                  child: _ClinicCardPng(
                    iconPath: c.iconPath, iconBg: c.iconBg,
                    name: c.name, spec: c.spec, rating: c.rating,
                    distance: c.distance, duration: c.duration,
                    availableToday: c.availableToday,
                    onTap: () => Navigator.pushNamed(context, Routes.clinicDetails, arguments: c.name),
                  ),
                );
              },
              childCount: _clinics.length,
            ),
          ),
        ],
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

// ── Data class ────────────────────────────────────────────────────────────

class _ClinicData {
  final String iconPath;
  final Color iconBg;
  final String name, spec, distance, duration;
  final double rating;
  final bool availableToday;

  const _ClinicData(this.iconPath, this.iconBg, this.name, this.spec,
      this.rating, this.distance, this.duration, this.availableToday);
}
