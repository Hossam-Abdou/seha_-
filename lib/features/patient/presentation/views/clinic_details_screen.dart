import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

/// [Routes.clinicDetails] — arguments: String clinicId
class ClinicDetailsScreen extends StatefulWidget {
  final String clinicId;
  const ClinicDetailsScreen({super.key, required this.clinicId});

  @override
  State<ClinicDetailsScreen> createState() => _ClinicDetailsScreenState();
}

class _ClinicDetailsScreenState extends State<ClinicDetailsScreen> {
  int _selectedDoc = 0;
  int? _selectedTime;

  // (iconAsset, isFemale, name, specialty, isAvailable)
  final _doctors = const [
    (Assets.iconsDoctorMale,   false, 'د. سالم العتيبي',  'أسنان تجميلية', true),
    (Assets.iconsDoctorFemale, true,  'د. نورة المطيري', 'تقويم',          true),
    (Assets.iconsDoctorMale,   false, 'د. فهد الرشيدي',  'جراحة فم',       false),
  ];

  final _times = ['9:00 ص','9:30 ص','10:00 ص','10:30 ص','11:00 ص','11:30 ص','12:00 م','4:00 م','4:30 م'];
  final _taken = {0, 4, 7};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
          slivers: [

        // ── Hero Header ──────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.patientGradient),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 28),
            child: Column(children: [
              Row(children: [
                GhostBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Text('العيادات', style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70)),
                // const Spacer(),
                // Image.asset(Assets.iconsMedicalRecords, width: 22, height: 22),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  width: 68, height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.35), width: 2),
                  ),
                  child: Center(
                    child: Image.asset(Assets.iconsClinicHospital, width: 36, height: 36),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('عيادة الشفاء التخصصية', style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text('أسنان • السالمية، الكويت', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text('⭐ 4.8 (128 تقييم)', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
                ])),
              ]),
            ]),
          ),
        ),

        // ── Stats card ────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppCard(
              padding: EdgeInsets.zero,
              shadows: AppColors.cardShadowLg,
              child: Row(children: [
                _Stat('3',   'أطباء'),
                Container(width: 1, height: 40, color: AppColors.border),
                _Stat('128', 'مريض'),
                Container(width: 1, height: 40, color: AppColors.border),
                _Stat('8',   'سنوات'),
              ]),
            ),
          ),
        ),

        // ── Doctor picker ─────────────────────────────────
        SliverToBoxAdapter(child: SectionRow(title: 'اختر الطبيب')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height*0.2,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _doctors.length,
              itemBuilder: (_, i) {
                final (iconPath, _, name, spec, isAvail) = _doctors[i];
                final isActive = _selectedDoc == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDoc = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(left: 12, bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.pLight : AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isActive ? AppColors.pPrimary : AppColors.border, width: 1.5),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: 50, height: 50,
                        decoration: const BoxDecoration(color: AppColors.pLight, shape: BoxShape.circle),
                        child: Center(
                          child: Image.asset(iconPath, width: 28, height: 28),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(name, style: AppTextStyles.label.copyWith(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w700)),
                      Text(spec, style: AppTextStyles.label.copyWith(fontSize: 10)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isAvail ? AppColors.pLight : AppColors.amberLight,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          isAvail ? 'متاح' : 'مشغول',
                          style: AppTextStyles.label.copyWith(
                            color: isAvail ? AppColors.pPrimary : AppColors.amber,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),

        // ── Available time slots ──────────────────────────
        SliverToBoxAdapter(
          child: const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Text(
              'الأوقات المتاحة — الأحد 6 أبريل',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text, fontFamily: 'Cairo'),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final isTaken    = _taken.contains(i);
                final isSelected = _selectedTime == i;
                return GestureDetector(
                  onTap: isTaken ? null : () => setState(() => _selectedTime = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: isTaken ? AppColors.bg : isSelected ? AppColors.pPrimary : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: isTaken ? Colors.transparent : isSelected ? AppColors.pPrimary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _times[i],
                        style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Cairo',
                          color: isTaken ? AppColors.textHint : isSelected ? Colors.white : AppColors.text,
                          decoration: isTaken ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: _times.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, childAspectRatio: 2.4, crossAxisSpacing: 10, mainAxisSpacing: 10,
            ),
          ),
        ),

        // ── Book button ───────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(
            child: AppButton(
              label: 'تأكيد الاختيار وتابع',
              onTap: _selectedTime == null
                  ? null
                  : () => Navigator.pushNamed(context, Routes.bookAppointment, arguments: widget.clinicId),
              bg: _selectedTime != null ? AppColors.pPrimary : AppColors.textHint,
            ),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String val, lab;
  const _Stat(this.val, this.lab);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(children: [
        Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.pPrimary, fontFamily: 'Cairo')),
        const SizedBox(height: 2),
        Text(lab, style: AppTextStyles.label),
      ]),
    ));
  }
}


