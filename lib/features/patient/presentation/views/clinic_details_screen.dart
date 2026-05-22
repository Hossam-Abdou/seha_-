import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubits/patient_cubit.dart';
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
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<PatientCubit>().fetchClinicDetails(widget.clinicId).then((_) {
      final state = context.read<PatientCubit>().state;
      if (state is PatientLoaded && state.doctors != null && state.doctors!.isNotEmpty) {
        _fetchSlots(state.doctors![_selectedDoc].id);
      }
    });
  }

  void _fetchSlots(String doctorId) {
    final dateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    context.read<PatientCubit>().fetchDoctorSlots(
      doctorId: doctorId,
      date: dateStr,
    );
  }

  String _getDayName(int day) {
    switch (day) {
      case 1: return 'الاثنين';
      case 2: return 'الثلاثاء';
      case 3: return 'الأربعاء';
      case 4: return 'الخميس';
      case 5: return 'الجمعة';
      case 6: return 'السبت';
      case 7: return 'الأحد';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<PatientCubit, PatientState>(
        builder: (context, state) {
          final bool isLoading = state is PatientLoading || 
                                 state is PatientInitial || 
                                 (state is PatientLoaded && (state.isClinicLoading ?? false));
          
          if (isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.pPrimary));
          } else if (state is PatientError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message, style: AppTextStyles.body, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'إعادة المحاولة',
                    onTap: () => context.read<PatientCubit>().fetchClinicDetails(widget.clinicId),
                  ),
                ],
              ),
            );
          }

          final loadedState = state as PatientLoaded;
          final clinic = loadedState.selectedClinic;
          final doctors = loadedState.doctors ?? [];

          return CustomScrollView(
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
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                        Text(clinic?.name ?? 'جاري التحميل...', style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                        Text('${clinic?.specialty?.name ?? "--"} • ${clinic?.location ?? "السالمية، الكويت"}', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text('⭐ ${clinic?.rating ?? 4.8} (128 تقييم)', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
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
                      _Stat(
                        '${loadedState.clinicStats?['doctors_count'] ?? doctors.length}', 
                        'أطباء',
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      _Stat(
                        '${loadedState.clinicStats?['total_patients'] ?? "0"}', 
                        'مريض',
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      _Stat(
                        '${loadedState.clinicStats?['total_appointments'] ?? "0"}', 
                        'موعد',
                      ),
                    ]),
                  ),
                ),
              ),

              // ── Doctor picker, Date Picker, Time Slots, Book Button ──────────────────
              if (doctors.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        Icon(Icons.person_off_rounded, size: 80, color: AppColors.textHint.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text('لا يوجد أطباء متاحون في هذه العيادة حالياً', 
                          style: GoogleFonts.cairo(fontSize: 16, color: AppColors.textHint, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                )
              else ...[
                // ── Doctor picker ─────────────────────────────────
                SliverToBoxAdapter(child: SectionRow(title: 'اختر الطبيب')),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.23,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: doctors.length,
                      itemBuilder: (_, i) {
                        final doc = doctors[i];
                        final isActive = _selectedDoc == i;
                        final iconPath = doc.gender == 'female' ? Assets.iconsDoctorFemale : Assets.iconsDoctorMale;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDoc = i;
                              _selectedTime = null;
                            });
                            _fetchSlots(doc.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 124,
                            margin: const EdgeInsets.only(left: 12, bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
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
                              Text(doc.name, 
                                style: AppTextStyles.label.copyWith(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w700),
                                maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                              Text(doc.specialty?.name ?? 'طبيب', 
                                style: AppTextStyles.label.copyWith(fontSize: 10),
                                maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: (doc.isAvailable ?? true) ? AppColors.pLight : AppColors.amberLight,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text(
                                  (doc.isAvailable ?? true) ? 'متاح' : 'مشغول',
                                  style: AppTextStyles.label.copyWith(
                                    color: (doc.isAvailable ?? true) ? AppColors.pPrimary : AppColors.amber,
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

                // ── Date Picker ──────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اختر التاريخ',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text, fontFamily: 'Cairo'),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 70,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 14, // Show 14 days
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (_, i) {
                              final date = DateTime.now().add(Duration(days: i));
                              final isSelected = date.year == _selectedDate.year &&
                                                 date.month == _selectedDate.month &&
                                                 date.day == _selectedDate.day;
                              
                              final dayName = _getDayName(date.weekday);
                              
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDate = date;
                                    _selectedTime = null;
                                  });
                                  if (doctors.isNotEmpty) {
                                    _fetchSlots(doctors[_selectedDoc].id);
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 55,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.pPrimary : AppColors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: isSelected ? AppColors.pPrimary : AppColors.border),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(dayName, style: TextStyle(fontSize: 10, color: isSelected ? Colors.white70 : AppColors.textSub, fontFamily: 'Cairo')),
                                      Text("${date.day}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.text, fontFamily: 'Cairo')),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Available time slots ──────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'الأوقات المتاحة',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text, fontFamily: 'Cairo'),
                        ),
                        if (loadedState.isSlotsLoading ?? false)
                          const SizedBox(width: 16, height: 16, child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.pPrimary))),
                      ],
                    ),
                  ),
                ),
                
                if (!(loadedState.isSlotsLoading ?? false) && (loadedState.availableSlots == null || loadedState.availableSlots!.isEmpty))
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: Text('لا توجد مواعيد متاحة في هذا اليوم', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textHint))),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) {
                          final slots = loadedState.availableSlots ?? [];
                          final isSelected = _selectedTime == i;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedTime = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.pPrimary : AppColors.white,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                                border: Border.all(
                                  color: isSelected ? AppColors.pPrimary : AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  slots[i],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Cairo',
                                    color: isSelected ? Colors.white : AppColors.text,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: (loadedState.availableSlots ?? []).length,
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 2.4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                    ),
                  ),

                // ── Book button ───────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverToBoxAdapter(
                    child: AppButton(
                      label: 'تأكيد الاختيار وتابع',
                      onTap: _selectedTime == null || loadedState.availableSlots == null
                          ? null
                          : () {
                              if (doctors.isNotEmpty) {
                                 final dateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
                                 Navigator.pushNamed(
                                   context, 
                                   Routes.bookAppointment, 
                                   arguments: {
                                     'clinicId': widget.clinicId,
                                     'doctorId': doctors[_selectedDoc].id,
                                     'date': dateStr,
                                     'time': loadedState.availableSlots![_selectedTime!],
                                   },
                                 );
                              }
                          },
                      bg: _selectedTime != null ? AppColors.pPrimary : AppColors.textHint.withOpacity(0.5),
                    ),
                  ),
                ),
              ],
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
