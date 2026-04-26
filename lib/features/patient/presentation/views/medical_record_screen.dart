// lib/features/patient/presentation/screens/medical_records_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../model/mdeical_record_model.dart';
import 'package:untitled7/generated/assets.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  RecordType? _filter;

  List<MedicalRecordModel> get _filtered =>
      _filter == null ? kMedicalRecords : kMedicalRecords.where((r) => r.type == _filter).toList();

  Map<String, List<MedicalRecordModel>> get _grouped {
    final map = <String, List<MedicalRecordModel>>{};
    for (final r in _filtered) {
      final year = r.date.split(' ').last;
      map.putIfAbsent(year, () => []).add(r);
    }
    return map;
  }

  static String _typeAsset(RecordType t) {
    switch (t) {
      case RecordType.dental:  return Assets.iconsDentalDentistry;
      case RecordType.cardio:  return Assets.iconsHeartCardiology;
      case RecordType.general: return Assets.iconsGeneralMedicine;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    final years   = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (n) { n.disallowIndicator(); return true; },
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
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
                    Image.asset(Assets.iconsMedicalRecords, width: 22, height: 22),
                  ]),
                  const SizedBox(height: 20),
                  // summary chips
                  Row(children: [
                    _SummaryChip(value: '${kMedicalRecords.length}', label: 'سجل كلي'),
                    const SizedBox(width: 10),
                    _SummaryChip(
                      value: '${kMedicalRecords.where((r) => r.date.contains('2026')).length}',
                      label: 'هذا العام',
                    ),
                    const SizedBox(width: 10),
                    _SummaryChip(
                      value: '${kMedicalRecords.map((r) => r.clinicName).toSet().length}',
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
                    _FilterChip(label: 'الكل',  iconAsset: null,                                active: _filter == null,               onTap: () => setState(() => _filter = null)),
                    const SizedBox(width: 8),
                    _FilterChip(label: 'أسنان', iconAsset: Assets.iconsDentalDentistry, active: _filter == RecordType.dental,  onTap: () => setState(() => _filter = RecordType.dental)),
                    const SizedBox(width: 8),
                    _FilterChip(label: 'قلب',   iconAsset: Assets.iconsHeartCardiology, active: _filter == RecordType.cardio,  onTap: () => setState(() => _filter = RecordType.cardio)),
                    const SizedBox(width: 8),
                    _FilterChip(label: 'عام',   iconAsset: Assets.iconsGeneralMedicine, active: _filter == RecordType.general, onTap: () => setState(() => _filter = RecordType.general)),
                  ],
                ),
              ),
            ),

            // ── Empty state ────────────────────────────────────────────
            if (_filtered.isEmpty)
              SliverFillRemaining(
                child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset(Assets.iconsMedicalRecords, width: 56, height: 56, color: AppColors.textHint),
                  const SizedBox(height: 14),
                  Text('لا توجد سجلات', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textSub)),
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
                      final records = grouped[year]!;
                      final rec     = records[i];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, i < records.length - 1 ? 12 : 0),
                        child: _RecordCard(
                          record: rec,
                          typeIconAsset: _typeAsset(rec.type),
                          onTap: () => Navigator.pushNamed(context, Routes.medicalRecordDetail, arguments: rec),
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
  final VoidCallback onTap;
  const _RecordCard({required this.record, required this.typeIconAsset, required this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      Row(children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(color: record.iconBg, borderRadius: BorderRadius.circular(14)),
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
            Text(record.date.split('،').last.trim(), style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textHint)),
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
          Expanded(child: Text(record.procedure, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub))),
        ]),
      ),
    ]),
  );
}