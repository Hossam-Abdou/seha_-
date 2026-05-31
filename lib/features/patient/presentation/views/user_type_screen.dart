import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

/// [Routes.userType]
/// User chooses Patient or Clinic before proceeding to login.
class UserTypeScreen extends StatelessWidget {
  const UserTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Logo mark
              // Container(
              //   width: 65, height: 60,
              //   decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(16)),
              //   child: Center(
              //     child: Image.asset(Assets.afyatik,),
              //   ),
              // ),
            Image.asset(
              Assets.afyatik,
              width: MediaQuery.sizeOf(context).height * 0.15,),
              Text('مرحباً بك في مواعيدي', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('حدد نوع حسابك للمتابعة', style: AppTextStyles.bodySm),
              const SizedBox(height: 32),

              // Patient card
              _TypeCard(
                gradient: AppColors.patientCardGradient,
                borderColor: AppColors.pMid,
                iconPath: Assets.iconsPatientPerson,
                iconBg: AppColors.pPrimary,
                title: 'مريض',
                subtitle: 'احجز مواعيد، اختر الطبيب، وتابع صحتك',
                arrowBg: AppColors.pLight,
                arrowColor: AppColors.pPrimary,
                onTap: () => Navigator.pushNamed(context, Routes.login),
              ),
              const SizedBox(height: 14),

              // Clinic card
              _TypeCard(
                gradient: AppColors.clinicCardGradient,
                borderColor: AppColors.cLight,
                iconPath: Assets.iconsClinicHospital,
                iconBg: AppColors.cPrimary,
                title: 'عيادة / طبيب',
                subtitle: 'أدر المواعيد والمرضى بكفاءة عالية',
                arrowBg: AppColors.cLight,
                arrowColor: AppColors.cPrimary,
                onTap: () => Navigator.pushNamed(context, Routes.clinicLogin),
              ),

              const Spacer(),
              Center(
                child: Text(
                  'الكويت • Kuwait',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Type selection card ───────────────────────────────────────────────────

class _TypeCard extends StatelessWidget {
  final LinearGradient gradient;
  final Color borderColor;
  final String iconPath, title, subtitle;
  final Color iconBg, arrowBg, arrowColor;
  final VoidCallback? onTap;

  const _TypeCard({
    required this.gradient,
    required this.borderColor,
    required this.iconPath,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.arrowBg,
    required this.arrowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(children: [
          // Icon
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(18)),
            child: Center(
              child: Image.asset(iconPath, width: 30, height: 30),
            ),
          ),
          const SizedBox(width: 18),
          // Text
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTextStyles.h4),
            const SizedBox(height: 4),
            Text(subtitle, style: AppTextStyles.bodySm.copyWith(height: 1.5)),
          ])),
          // Arrow
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: arrowBg, shape: BoxShape.circle),
            child: Center(child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: arrowColor)),
          ),
        ]),
      ),
    );
  }
}
