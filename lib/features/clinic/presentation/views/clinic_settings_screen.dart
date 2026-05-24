import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../cubits/clinic_cubit.dart';
import '../../../../features/auth/presentation/cubits/auth_cubit.dart';
import '../../../../data/models/clinic_model.dart';
import '../../../../data/models/doctor_model.dart';

class ClinicSettingsScreen extends StatefulWidget {
  const ClinicSettingsScreen({super.key});

  @override
  State<ClinicSettingsScreen> createState() => _ClinicSettingsScreenState();
}

class _ClinicSettingsScreenState extends State<ClinicSettingsScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId != null && mounted) {
      context.read<ClinicCubit>().fetchClinicProfile(clinicId);
      context.read<ClinicCubit>().fetchClinicDoctors(clinicId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<ClinicCubit, ClinicState>(
        builder: (context, state) {
          ClinicModel? profile;
          List<DoctorModel> doctors = [];
          bool isLoading = state is ClinicLoading;

          if (state is ClinicLoaded) {
            profile = state.profile;
            doctors = state.doctors ?? [];
          } else {
            // Restore from cubit's last known data so state transitions
            // (ClinicActionSuccess, ClinicLoading) don't wipe the UI
            final cubit = context.read<ClinicCubit>();
            profile = cubit.lastLoadedData?.profile ?? profile;
            doctors = cubit.lastLoadedData?.doctors ?? doctors;
          }

          return CustomScrollView(slivers: [
            // ── Blue header with clinic profile ──────────────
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
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('إعدادات العيادة',
                          style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      Text('إدارة بيانات وأوقات العيادة',
                          style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.75))),
                      const SizedBox(height: 18),
                      Row(children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.35),
                                  width: 2)),
                          child: Center(
                            child: Image.asset(Assets.iconsClinicHospital,
                                width: 28, height: 28),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(profile?.name ?? 'جاري التحميل...',
                                  style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white)),
                              Text(
                                  '${profile?.specialty?.name ?? "عيادة"} • ${profile?.location ?? "الكويت"}',
                                  style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13,
                                      color: Colors.white70)),
                            ])),
                        TextButton(
                          onPressed: profile == null ? null : () => Navigator.pushNamed(
                            context,
                            Routes.editClinicProfile,
                            arguments: profile,
                          ),
                          style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              shape: const StadiumBorder()),
                          child: const Text('تعديل',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ]),
              ),
            ),

            // ── Settings sections ─────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                  delegate: SliverChildListDelegate([
                // Clinic info
                _ClinicSection(title: 'معلومات العيادة', children: [
                  _ClinicSettingItem(Assets.iconsClinicHospital, AppColors.cLight,
                      'اسم العيادة', profile?.name ?? '...'),
                  _ClinicSettingItem(
                      Assets.iconsPhoneCall,
                      AppColors.amberLight,
                      'رقم التواصل',
                      profile?.phone ?? '+965 ....'),
                ]),
                const SizedBox(height: 14),

                // Working hours


                // _ClinicSection(title: 'ساعات العمل', children: [
                //   _ClinicSettingItem(
                //       Assets.iconsTimeClock,
                //       AppColors.cLight,
                //       'أوقات الدوام',
                //       profile?.workingHours ?? '9:00 ص – 8:00 م',
                //       onTap: () =>
                //           Navigator.pushNamed(context, Routes.clinicHours)),
                //   _ClinicSettingToggle(
                //       Assets.iconsCheckmarkDone,
                //       AppColors.greenLight,
                //       'قبول المواعيد الجديدة',
                //       true),
                // ]),
                // const SizedBox(height: 14),

                // Doctors
                _ClinicSection(title: 'الأطباء', children: [
                  if (isLoading && doctors.isEmpty)
                    const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()))
                  else if (doctors.isEmpty)
                    const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('لا يوجد أطباء مضافين')))
                  else
                    ...doctors.map((d) => _ClinicDoctorItem(
                          d.gender?.toLowerCase() == 'female'
                              ? Assets.iconsDoctorFemale
                              : Assets.iconsDoctorMale,
                          d.name,
                          d.specialty?.name ?? 'طبيب',
                          d.isAvailable ?? true,
                          onTap: () => Navigator.pushNamed(
                              context, Routes.clinicDoctorDetails,
                              arguments: d.id),
                        )),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.clinicAddDoctor),
                      child: Row(children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                              color: AppColors.cLight,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Center(
                              child: Icon(Icons.add_rounded,
                                  color: AppColors.cPrimary, size: 20)),
                        ),
                        const SizedBox(width: 12),
                        Text('إضافة طبيب جديد',
                            style: AppTextStyles.bodyMd
                                .copyWith(color: AppColors.cPrimary)),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 14),

                // Subscription & reports
                _ClinicSection(title: 'الاشتراك والتقارير', children: [
                  _ClinicSettingItem(Assets.iconsPremiumDiamond,
                      AppColors.amberLight, 'الباقة الحالية', 'يتجدد قريباً',
                      badge: 'مميز'),
                  _ClinicSettingItem(Assets.iconsTimeClock, AppColors.redLight,
                      'تغيير كلمة المرور', '',
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.changeClinicPassword)),
                  _ClinicSettingItem(Assets.iconsStatsChart, AppColors.greenLight,
                      'التقارير والإحصائيات', '',
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.clinicReports)),
                ]),
                const SizedBox(height: 24),

                // ── Logout ───────────────────────────────────────
                AppButton(
                  label: '🚪 تسجيل الخروج',
                  bg: AppColors.redLight,
                  textColor: AppColors.red,
                  onTap: () async {
                    await context.read<AuthCubit>().logout();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                          context, Routes.userType, (route) => false);
                    }
                  },
                ),
                const SizedBox(height: 32),
              ])),
            ),
          ]);
        },
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────

class _ClinicSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _ClinicSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 8, right: 4),
        child: Text(title.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 11)),
      ),
      AppCard(padding: EdgeInsets.zero, child: Column(children: children)),
    ]);
  }
}

class _ClinicSettingItem extends StatelessWidget {
  final String iconPath, label, sub;
  final Color iconBg;
  final VoidCallback? onTap;
  final String? badge;

  const _ClinicSettingItem(this.iconPath, this.iconBg, this.label, this.sub, {this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Center(
              child: Image.asset(iconPath, width: 18, height: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTextStyles.bodyMd),
            if (sub.isNotEmpty) Text(sub, style: AppTextStyles.caption),
          ])),
          if (badge != null) Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.amberLight, borderRadius: BorderRadius.circular(100)),
            child: Text(badge!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amber)),
          ),
          if (badge == null) const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
        ]),
      ),
    );
  }
}

class _ClinicSettingToggle extends StatefulWidget {
  final String iconPath, label;
  final Color iconBg;
  final bool initial;
  const _ClinicSettingToggle(this.iconPath, this.iconBg, this.label, this.initial);
  @override
  State<_ClinicSettingToggle> createState() => _ClinicSettingToggleState();
}
class _ClinicSettingToggleState extends State<_ClinicSettingToggle> {
  late bool _on;
  @override void initState() { super.initState(); _on = widget.initial; }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: widget.iconBg, borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: Image.asset(widget.iconPath, width: 18, height: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(widget.label, style: AppTextStyles.bodyMd)),
        GestureDetector(
          onTap: () => setState(() => _on = !_on),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 24,
            decoration: BoxDecoration(
              color: _on ? AppColors.cPrimary : AppColors.border,
              borderRadius: BorderRadius.circular(12),
            ),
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

class _ClinicDoctorItem extends StatelessWidget {
  final String iconPath, name, specialty;
  final bool isActive;
  final VoidCallback? onTap;
  const _ClinicDoctorItem(this.iconPath, this.name, this.specialty, this.isActive,
      {this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration:
                BoxDecoration(color: AppColors.cLight, shape: BoxShape.circle),
            child: Center(
              child: Image.asset(iconPath, width: 22, height: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: AppTextStyles.bodyMd),
                RichText(
                    text: TextSpan(
                  text: '$specialty • ',
                  style: AppTextStyles.caption,
                  children: [
                    TextSpan(
                      text: isActive ? 'فعّال' : 'غير فعّال',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isActive ? AppColors.green : AppColors.textHint),
                    )
                  ],
                )),
              ])),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 13, color: AppColors.textHint),
        ]),
      ),
    );
  }
}
