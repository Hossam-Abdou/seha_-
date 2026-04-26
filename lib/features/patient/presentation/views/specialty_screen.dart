import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

/// Navigated to via [Routes.specialtyScreen]
/// Arguments: String specialty name
class SpecialtyScreen extends StatefulWidget {
  final String specialty;
  const SpecialtyScreen({super.key, required this.specialty});

  @override
  State<SpecialtyScreen> createState() => _SpecialtyScreenState();
}

class _SpecialtyScreenState extends State<SpecialtyScreen> {
  int _filter = 0;
  final _filters = ['الكل', 'الأقرب', 'الأعلى تقييماً', 'متاح اليوم'];

  static const _clinics = [
    _D(Assets.iconsClinicHospital,  Color(0xFFE6F7F5), 'عيادة الشفاء التخصصية',  'أسنان تجميلية، تقويم، جراحة فم', 4.8, '1.2 كم', '15 د', '3', true),
    _D(Assets.iconsDentalDentistry, Color(0xFFF0FDF4), 'مركز الأسنان التخصصي',   'زراعة أسنان، ابتسامة هوليوود',   4.9, '2.8 كم', '25 د', '5', true),
    _D(Assets.iconsDentalDentistry, Color(0xFFFFFBEB), 'عيادة الابتسامة الكويت', 'تبييض، تقويم شفاف',               4.6, '4.1 كم', '35 د', null, false),
    _D(Assets.iconsClinicHospital,  Color(0xFFEFF6FF), 'مجمع الكويت للأسنان',    'تخصصات متعددة',                   4.7, '6.3 كم', '50 د', '8', true),
  ];

  // Map specialty name → icon asset
  static const _specIconMap = {
    'أسنان': Assets.iconsDentalDentistry,
    'عيون':  Assets.iconsEyesOphthalmology,
    'قلب':   Assets.iconsHeartCardiology,
    'عظام':  Assets.iconsBonesOrthopedics,
    'أعصاب': Assets.iconsBrainNeurology,
    'أطفال': Assets.iconsPediatricsChildren,
    'عام':   Assets.iconsGeneralMedicine,
  };

  String get _heroIconPath =>
      _specIconMap[widget.specialty] ?? Assets.iconsClinicHospital;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        // ── Hero ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.patientGradient),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              right: 20, left: 20, bottom: 28,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                GhostBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Text('التخصصات', style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70)),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.35), width: 2),
                  ),
                  child: Center(
                    child: Image.asset(_heroIconPath, width: 30, height: 30),
                  ),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    widget.specialty.isEmpty ? 'البحث' : widget.specialty,
                    style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  Text('14 عيادة متاحة في الكويت', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                ]),
              ]),
            ]),
          ),
        ),

        // ── Search bar ────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.cardShadow,
              ),
              child: Row(children: [
                Image.asset(Assets.iconsPatientNavSearch, width: 18, height: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('ابحث في هذا التخصص...', style: AppTextStyles.bodySm)),
              ]),
            ),
          ),
        ),

        // ── Filter chips ──────────────────────────────────
        SliverToBoxAdapter(
          child: SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              itemCount: _filters.length,
              itemBuilder: (_, i) {
                final isActive = _filter == i;
                return GestureDetector(
                  onTap: () => setState(() => _filter = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.pPrimary : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: isActive ? AppColors.pPrimary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Text(_filters[i], style: AppTextStyles.bodySm.copyWith(
                      color: isActive ? Colors.white : AppColors.textSub,
                      fontWeight: FontWeight.w700, fontSize: 12,
                    )),
                  ),
                );
              },
            ),
          ),
        ),

        // ── Results count & sort ──────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(children: [
              Text('14 نتيجة', style: AppTextStyles.caption),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.sort_rounded, size: 14, color: AppColors.textSub),
                  const SizedBox(width: 4),
                  Text('ترتيب', style: AppTextStyles.caption),
                ]),
              ),
            ]),
          ),
        ),

        // ── Clinics list ──────────────────────────────────
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) {
              final c = _clinics[i];
              return Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, i < _clinics.length - 1 ? 12 : 24),
                child: AppCard(
                  onTap: () => Navigator.pushNamed(context, Routes.clinicDetails, arguments: c.name),
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(color: c.iconBg, borderRadius: BorderRadius.circular(15)),
                        child: Center(
                          child: Image.asset(c.iconPath, width: 26, height: 26),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.name, style: AppTextStyles.bodyMd.copyWith(fontSize: 15)),
                        const SizedBox(height: 3),
                        Text(c.spec, style: AppTextStyles.caption),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.amberLight, borderRadius: BorderRadius.circular(AppRadius.full)),
                        child: Text('⭐ ${c.rating}', style: AppTextStyles.label.copyWith(color: AppColors.amber, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      _MetaChip(iconPath: Assets.iconsLocationPin, label: c.distance),
                      const SizedBox(width: 6),
                      _MetaChip(iconPath: Assets.iconsTimeClock, label: c.duration),
                      if (c.doctors != null) ...[
                        const SizedBox(width: 6),
                        _MetaChip(iconPath: Assets.iconsDoctorMale, label: '${c.doctors} أطباء'),
                      ],
                      const Spacer(),
                      if (c.available)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(AppRadius.full)),
                          child: Text('متاح اليوم', style: AppTextStyles.label.copyWith(color: AppColors.pPrimary, fontSize: 11)),
                        ),
                    ]),
                  ]),
                ),
              );
            },
            childCount: _clinics.length,
          ),
        ),
      ]),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String iconPath;
  final String label;
  const _MetaChip({required this.iconPath, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(iconPath, width: 11, height: 11),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.label.copyWith(color: AppColors.textSub, fontSize: 11)),
      ]),
    );
  }
}

class _D {
  final String iconPath, name, spec, distance, duration;
  final Color iconBg;
  final double rating;
  final String? doctors;
  final bool available;
  const _D(this.iconPath, this.iconBg, this.name, this.spec, this.rating,
      this.distance, this.duration, this.doctors, this.available);
}
