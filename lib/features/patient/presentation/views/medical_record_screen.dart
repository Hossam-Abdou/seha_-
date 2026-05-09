import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/medical_record_model.dart';
import '../cubits/patient_cubit.dart';
import 'package:untitled7/generated/assets.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  String? _filterType;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null && mounted) {
      await context.read<PatientCubit>().fetchMedicalRecords(userId);
    }
  }

  List<MedicalRecordModel> _filterRecords(List<MedicalRecordModel> records) {
    if (_filterType == null || _filterType == 'الكل') return records;
    return records.where((r) {
      final spec = r.specialty.toLowerCase();
      if (_filterType == 'أسنان') return spec.contains('أسنان');
      if (_filterType == 'قلب') return spec.contains('قلب');
      if (_filterType == 'عام') return !spec.contains('أسنان') && !spec.contains('قلب');
      return true;
    }).toList();
  }

  Map<String, List<MedicalRecordModel>> _groupRecords(List<MedicalRecordModel> records) {
    final map = <String, List<MedicalRecordModel>>{};
    for (final r in records) {
      final date = r.date ?? '';
      String year = 'غير محدد';
      if (date.isNotEmpty) {
        // Assuming date format is YYYY-MM-DD or contains year
        final parts = date.split('-');
        if (parts.length > 0) year = parts[0];
      }
      map.putIfAbsent(year, () => []).add(r);
    }
    return map;
  }

  String _getRecordIcon(String specialty) {
    final s = specialty.toLowerCase();
    if (s.contains('أسنان')) return Assets.iconsDentalDentistry;
    if (s.contains('قلب')) return Assets.iconsHeartCardiology;
    return Assets.iconsGeneralMedicine;
  }

  Color _getRecordBg(String specialty) {
    final s = specialty.toLowerCase();
    if (s.contains('أسنان')) return const Color(0xFFE6F7F5);
    if (s.contains('قلب')) return const Color(0xFFEFF6FF);
    return const Color(0xFFF0FDF4);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<PatientCubit, PatientState>(
        listener: (context, state) {
          if (state is PatientActionError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message, style: GoogleFonts.cairo()),
              backgroundColor: AppColors.red,
              behavior: SnackBarBehavior.floating,
            ));
          }
        },
        builder: (context, state) {
          final isLoading = state is PatientLoading || (state is PatientLoaded && (state.isRecordsLoading ?? false));
          final records = (state is PatientLoaded) ? (state.medicalRecords ?? []) : <MedicalRecordModel>[];
          final filtered = _filterRecords(records);
          final grouped = _groupRecords(filtered);
          final years = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

          return RefreshIndicator(
            onRefresh: _loadData,
            color: AppColors.pPrimary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── Hero ──────────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(gradient: AppColors.patientGradient),
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 12,
                      right: 20, left: 20, bottom: 28,
                    ),
                    child: Column(children: [
                      Row(children: [
                        GhostBackButton(onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 10),
                        Text('السجلات الطبية',
                            style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        const Spacer(),
                        Image.asset(Assets.iconsMedicalRecords, width: 22, height: 22, color: Colors.white),
                      ]),
                      const SizedBox(height: 20),
                      // summary chips
                      Row(children: [
                        _SummaryChip(value: '${records.length}', label: 'سجل كلي'),
                        const SizedBox(width: 10),
                        _SummaryChip(
                          value: '${records.where((r) => r.date?.contains('2026') ?? false).length}',
                          label: 'هذا العام',
                        ),
                        const SizedBox(width: 10),
                        _SummaryChip(
                          value: '${records.map((r) => r.clinicId).toSet().length}',
                          label: 'عيادات',
                        ),
                      ]),
                    ]),
                  ),
                ),

                // ── Filter tabs ────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 54,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                      children: [
                        _FilterChip(label: 'الكل',  iconAsset: null,                                active: _filterType == null || _filterType == 'الكل', onTap: () => setState(() => _filterType = null)),
                        const SizedBox(width: 8),
                        _FilterChip(label: 'أسنان', iconAsset: Assets.iconsDentalDentistry, active: _filterType == 'أسنان',  onTap: () => setState(() => _filterType = 'أسنان')),
                        const SizedBox(width: 8),
                        _FilterChip(label: 'قلب',   iconAsset: Assets.iconsHeartCardiology, active: _filterType == 'قلب',  onTap: () => setState(() => _filterType = 'قلب')),
                        const SizedBox(width: 8),
                        _FilterChip(label: 'عام',   iconAsset: Assets.iconsGeneralMedicine, active: _filterType == 'عام', onTap: () => setState(() => _filterType = 'عام')),
                      ],
                    ),
                  ),
                ),

                // ── Content ────────────────────────────────────────────
                if (isLoading && records.isEmpty)
                  const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
                else if (records.isEmpty)
                  SliverFillRemaining(
                    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset(Assets.iconsMedicalRecords, width: 56, height: 56, color: AppColors.textHint),
                      const SizedBox(height: 14),
                      Text('لا توجد سجلات حالياً', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textSub)),
                      const SizedBox(height: 8),
                      Text('سجلاتك الطبية ستظهر هنا بعد زيارة العيادة', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textHint)),
                    ])),
                  )
                else
                  for (final year in years) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(year, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textHint, letterSpacing: 0.8)),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (_, i) {
                          final yearRecords = grouped[year]!;
                          final rec = yearRecords[i];
                          return Padding(
                            padding: EdgeInsets.fromLTRB(20, 0, 20, i < yearRecords.length - 1 ? 12 : 0),
                            child: _RecordCard(
                              record: rec,
                              typeIconAsset: _getRecordIcon(rec.specialty),
                              iconBg: _getRecordBg(rec.specialty),
                              onTap: () => Navigator.pushNamed(context, Routes.medicalRecordDetail, arguments: rec.id),
                            ),
                          );
                        },
                        childCount: grouped[year]!.length,
                      ),
                    ),
                  ],

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  final String value, label;
  const _SummaryChip({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(value, style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 2),
        Text(label,  style: GoogleFonts.cairo(fontSize: 11, color: Colors.white.withOpacity(0.75))),
      ]),
    ),
  );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String? iconAsset;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.iconAsset, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.pPrimary : AppColors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: active ? AppColors.pPrimary : AppColors.border, width: 1.5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (iconAsset != null) ...[
          Image.asset(iconAsset!, width: 14, height: 14, color: active ? Colors.white : AppColors.textSub),
          const SizedBox(width: 6),
        ],
        Text(label, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.textSub)),
      ]),
    ),
  );
}

class _RecordCard extends StatelessWidget {
  final MedicalRecordModel record;
  final String typeIconAsset;
  final Color iconBg;
  final VoidCallback onTap;
  const _RecordCard({required this.record, required this.typeIconAsset, required this.iconBg, required this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      Row(children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
          child: Center(child: Image.asset(typeIconAsset, width: 26, height: 26)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(record.clinicName, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
          const SizedBox(height: 2),
          Text('${record.doctorName} • ${record.specialty}', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub)),
          const SizedBox(height: 6),
          Row(children: [
            Image.asset(Assets.iconsTimeClock, width: 12, height: 12, color: AppColors.textHint),
            const SizedBox(width: 4),
            Text(record.date ?? '', style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textHint)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Image.asset(Assets.iconsCheckmarkDone, width: 10, height: 10, color: AppColors.green),
                const SizedBox(width: 3),
                Text('مكتمل', style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green)),
              ]),
            ),
          ]),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
      ]),
      const SizedBox(height: 10),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          Image.asset(Assets.iconsMedicinePills, width: 14, height: 14, color: AppColors.textSub),
          const SizedBox(width: 6),
          Expanded(child: Text(record.procedure ?? 'كشف طبي', style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub))),
        ]),
      ),
    ]),
  );
}