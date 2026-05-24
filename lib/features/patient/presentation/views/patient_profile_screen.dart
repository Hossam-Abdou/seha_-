import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

import '../cubits/patient_cubit.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<PatientCubit, PatientState>(
        builder: (context, state) {
          final loadedState = state is PatientLoaded ? state : null;
          final profile = loadedState?.profile;
          final appointments = loadedState?.appointments ?? [];
          
          final upcomingCount = appointments.where((a) => a.status != 'cancelled' && a.status != 'done').length;
          final clinicsCount = appointments.map((a) => a.clinicId).toSet().length;

          return CustomScrollView(
            slivers: [
              // Hero
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(gradient: AppColors.patientGradient),
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 52),
                  child: Column(children: [
                    Container(
                      width: 84, height: 84,
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 3)),
                      child: Center(child: Image.asset(Assets.iconsPatientPerson, width: 40, height: 40)),
                    ),
                    const SizedBox(height: 14),
                    Text(profile?.name ?? 'تحميل...', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(profile?.phone ?? '', style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70)),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(AppRadius.full), border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text('تعديل الملف', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),

              // Stats (floating)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 8),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    shadows: AppColors.cardShadowLg,
                    child: Row(children: [
                      _Stat('${appointments.length}', 'موعد كلي'),
                      Container(width: 1, height: 40, color: AppColors.border),
                      _Stat('$clinicsCount', 'عيادات'),
                      Container(width: 1, height: 40, color: AppColors.border),
                      _Stat('$upcomingCount', 'قادمة'),
                    ]),
                  ),
                ),
              ),

              // Health card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.pPrimary, AppColors.pAccent]), borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('🩺 ملفي الصحي', style: GoogleFonts.cairo(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Row(children: [
                        _HealthChip('فصيلة الدم', profile?.bloodType ?? '—'),
                        const SizedBox(width: 20),
                        _HealthChip('الجنس', profile?.gender == 'male' ? 'ذكر' : (profile?.gender == 'female' ? 'أنثى' : '—')),
                        const SizedBox(width: 20),
                        _HealthChip('الحساسية',
                          (profile?.allergies != null && profile!.allergies!.isNotEmpty)
                            ? (profile.allergies!.length > 12 ? '${profile.allergies!.substring(0, 12)}…' : profile.allergies!)
                            : 'لا يوجد'),
                      ]),
                    ]),
                  ),
                ),
              ),

              // Personal info group
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                sliver: SliverToBoxAdapter(
                  child: AppCard(padding: EdgeInsets.zero, child: Column(children: [
                    SettingsItem(iconBg: AppColors.pLight, iconAsset: Assets.iconsPatientPerson, label: 'الاسم الكامل', value: profile?.name ?? '—', onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.cLight, iconAsset: Assets.iconsPhoneCall, label: 'رقم الجوال', value: profile?.phone ?? '—', onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.amberLight, iconAsset: Assets.iconsTimeClock, label: 'تاريخ الميلاد', value: profile?.birthDate ?? '—', onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.redLight, iconAsset: Assets.iconsBloodType, label: 'فصيلة الدم', value: profile?.bloodType ?? '—', onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(
                      iconBg: AppColors.amberLight,
                      iconAsset: Assets.iconsDocumentFile,
                      label: 'الحساسية',
                      value: (profile?.allergies != null && profile!.allergies!.isNotEmpty)
                          ? profile.allergies!
                          : 'لا يوجد',
                      onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit),
                    ),
                  ])),
                ),
              ),

              // App settings group
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                sliver: SliverToBoxAdapter(
                  child: AppCard(padding: EdgeInsets.zero, child: Column(children: [
                    SettingsItem(iconBg: AppColors.pLight, iconAsset: Assets.iconsPaymentCard, label: 'طرق الدفع', value: 'KNET ✓'),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(
                      iconBg: AppColors.cLight, iconAsset: Assets.iconsNotificationBell, label: 'الإشعارات',
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(AppRadius.full)), child: Text('2', style: AppTextStyles.label.copyWith(color: Colors.white, fontSize: 10))),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
                      ]),
                      onTap: () => Navigator.pushNamed(context, Routes.patientNotifications),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.amberLight, iconAsset: Assets.iconsLanguageGlobe, label: 'اللغة', value: 'العربية'),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.greenLight, iconAsset: Assets.iconsSecurityLock, label: 'الأمان والخصوصية', onTap: () => Navigator.pushNamed(context, Routes.patientSettings)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.pLight, iconAsset: Assets.iconsMedicalRecords, label: 'السجلات الطبية', onTap: () => Navigator.pushNamed(context, Routes.medicalRecords)),
                    const Divider(height: 1, color: AppColors.border),
                    SettingsItem(iconBg: AppColors.amberLight, iconAsset: Assets.iconsMessagesChat, label: 'تواصل معنا'),
                  ])),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverToBoxAdapter(
                  child: AppButton(
                    label: '🚪 تسجيل الخروج', 
                    bg: AppColors.redLight, 
                    textColor: AppColors.red,
                    onTap: () async {
                      await context.read<AuthCubit>().logout();
                      if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.userType, (route) => false);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String val, lab;
  const _Stat(this.val, this.lab);
  @override
  Widget build(BuildContext context) {
    return Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Column(children: [
      Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.pPrimary, fontFamily: 'Cairo')),
      Text(lab, style: AppTextStyles.label),
    ])));
  }
}

class _HealthChip extends StatelessWidget {
  final String label, value;
  const _HealthChip(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.cairo(fontSize: 11, color: Colors.white70)),
      Text(value, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
    ]);
  }
}
