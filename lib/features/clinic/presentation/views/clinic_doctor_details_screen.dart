import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/doctor_model.dart';
import '../../../../data/models/working_hours_model.dart';
import '../../../../generated/assets.dart';
import '../cubits/clinic_cubit.dart';

class ClinicDoctorDetailsScreen extends StatefulWidget {
  final String doctorId;
  const ClinicDoctorDetailsScreen({super.key, required this.doctorId});

  @override
  State<ClinicDoctorDetailsScreen> createState() => _ClinicDoctorDetailsScreenState();
}

class _ClinicDoctorDetailsScreenState extends State<ClinicDoctorDetailsScreen> {
  String? _selectedDay;

  @override
  void initState() {
    super.initState();
    // Assuming fetchDoctorDetails exists or we use the one in state
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<ClinicCubit, ClinicState>(
        builder: (context, state) {
          DoctorModel? doctor;
          final cubit = context.read<ClinicCubit>();
          final allDoctors = (state is ClinicLoaded ? state.doctors : null) ?? cubit.lastLoadedData?.doctors ?? [];

          try {
            doctor = allDoctors.firstWhere((d) => d.id == widget.doctorId);
          } catch (_) {
            doctor = null;
          }

          if (doctor == null) {
            return Scaffold(
              appBar: AppBar(leading: const AppBackButton()),
              body: const Center(child: Text('لم يتم العثور على بيانات الطبيب')),
            );
          }

          // Inside build method
          final workingHours = doctor.workingHours?.days ?? {};
          final availableDays = workingHours.entries
              .where((e) => e.value != null && e.value!.isOpen)
              .toList();

// Ensure _selectedDay is always valid
          if (_selectedDay == null && availableDays.isNotEmpty) {
            _selectedDay = availableDays.first.key;
          } else if (availableDays.isEmpty) {
            _selectedDay = null;
          }
          
          if (_selectedDay == null && availableDays.isNotEmpty) {
            _selectedDay = availableDays.first.key;
          }

          return CustomScrollView(
            slivers: [
              // ── Modern Header ────────────────────────────────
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
                    bottom: 30,
                    left: 20,
                    right: 20,
                  ),
                  child: Column(children: [
                    Row(children: [
                      GhostBackButton(onTap: () => Navigator.pop(context)),
                      const Spacer(),
                    ]),
                    const SizedBox(height: 10),
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Center(
                        child: Image.asset(doctor.gender?.toLowerCase() == 'female' 
                            ? Assets.iconsDoctorFemale 
                            : Assets.iconsDoctorMale, width: 54, height: 54),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(doctor.name, 
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                    Text(doctor.specialty?.name ?? 'طبيب', 
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.white.withOpacity(0.85))),
                  ]),
                ),
              ),

              // ── Content ──────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Stats
                    Row(children: [
                      _StatItem(Icons.star_rounded, AppColors.amber, '4.8', 'التقييم'),
                      const SizedBox(width: 12),
                      _StatItem(Icons.work_history_rounded, AppColors.cPrimary, '${doctor.yearsExperience ?? 0}', 'سنوات خبرة'),
                      const SizedBox(width: 12),
                      _StatItem(Icons.groups_rounded, AppColors.green, '+150', 'مريض'),
                    ]),
                    const SizedBox(height: 24),

                    // Bio
                    if (doctor.bio != null && doctor.bio!.isNotEmpty) ...[
                      Text('نبذة عن الطبيب', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(doctor.bio!, 
                          style: AppTextStyles.bodySm.copyWith(height: 1.6, color: AppColors.textSub)),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Working Days Chip Selector
                    Text('أيام العمل المتاحة', style: AppTextStyles.label),
                    const SizedBox(height: 12),
                    if (availableDays.isEmpty)
                      const AppCard(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد مواعيد عمل محددة')))
                    else
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableDays.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final entry = availableDays[i];
                            final isSelected = _selectedDay?.toLowerCase() == entry.key.toLowerCase();                            return GestureDetector(
                              onTap: () => setState(() => _selectedDay = entry.key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 18),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.cPrimary : AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: isSelected ? [BoxShadow(color: AppColors.cPrimary.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))] : [],
                                  border: Border.all(color: isSelected ? AppColors.cPrimary : AppColors.border.withOpacity(0.5)),
                                ),
                                child: Center(
                                  child: Text(_translateDay(entry.key), 
                                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, 
                                      color: isSelected ? Colors.white : AppColors.textSub)),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 20),

                    // Selected Day Schedule
                    if (_selectedDay != null && workingHours[_selectedDay!] != null)
                      AppCard(
                        padding: const EdgeInsets.all(20),
                        color: AppColors.cLight.withOpacity(0.5),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.cPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.access_time_filled_rounded, color: AppColors.cPrimary, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('ساعات العمل (${_translateDay(_selectedDay!)})', style: AppTextStyles.caption),
                            const SizedBox(height: 2),
                            Text(
                                workingHours[_selectedDay!]!.timeString,
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)),
                          ])),
                        ]),
                      ),
                    
                    const SizedBox(height: 20),
                    // ── Edit Schedule Button ─────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          Routes.updateDoctorSchedule,
                          arguments: doctor,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.cPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.edit_calendar_rounded, color: Colors.white, size: 18),
                        label: const Text('تعديل جدول العمل',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 100), // Spacing for bottom
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  String _translateDay(String day) {
    switch (day.toLowerCase()) {
      case 'sunday': return 'الأحد';
      case 'monday': return 'الاثنين';
      case 'tuesday': return 'الثلاثاء';
      case 'wednesday': return 'الأربعاء';
      case 'thursday': return 'الخميس';
      case 'friday': return 'الجمعة';
      case 'saturday': return 'السبت';
      default: return day;
    }
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value, label;
  const _StatItem(this.icon, this.color, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text)),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Cairo', fontSize: 10, color: AppColors.textHint)),
        ]),
      ),
    );
  }
}
