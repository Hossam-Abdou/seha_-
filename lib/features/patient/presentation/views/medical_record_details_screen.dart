import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/medical_record_model.dart';
import '../cubits/patient_cubit.dart';
import 'package:untitled7/generated/assets.dart';

class MedicalRecordDetailScreen extends StatefulWidget {
  final String recordId;
  const MedicalRecordDetailScreen({super.key, required this.recordId});

  @override
  State<MedicalRecordDetailScreen> createState() => _MedicalRecordDetailScreenState();
}

class _MedicalRecordDetailScreenState extends State<MedicalRecordDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails({bool forceRefresh = false}) async {
    await context.read<PatientCubit>().fetchMedicalRecordDetails(widget.recordId, forceRefresh: forceRefresh);
  }

  String _getRecordIcon(String specialty) {
    final s = specialty.toLowerCase();
    if (s.contains('أسنان')) return Assets.iconsDentalDentistry;
    if (s.contains('قلب')) return Assets.iconsHeartCardiology;
    return Assets.iconsGeneralMedicine;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<PatientCubit, PatientState>(
        builder: (context, state) {
          final isLoading = state is PatientLoading || (state is PatientLoaded && (state.isRecordDetailLoading ?? false));
          final record = (state is PatientLoaded) ? state.selectedRecord : null;
 
          if (isLoading && record == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (record == null) {
            String errorMsg = 'لم يتم العثور على السجل';
            if (state is PatientActionError) {
              errorMsg = state.message;
            }
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppColors.red),
                  const SizedBox(height: 16),
                  Text(errorMsg, style: GoogleFonts.cairo(fontSize: 16), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 120,
                    child: AppButton(label: 'إعادة المحاولة', onTap: () => _loadDetails(forceRefresh: true)),
                  ),
                  TextButton(onPressed: () => Navigator.pop(context), child: Text('رجوع', style: GoogleFonts.cairo(color: AppColors.textHint))),
                ],
              ),
            );
          }

          if (state is PatientActionError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message, style: GoogleFonts.cairo()),
                backgroundColor: AppColors.red,
                behavior: SnackBarBehavior.floating,
              ));
            });
          }

          return RefreshIndicator(
            onRefresh: () async => _loadDetails(forceRefresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── Hero ──────────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(gradient: AppColors.patientGradient),
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 12,
                      right: 20, left: 20, bottom: 36,
                    ),
                    child: Column(children: [
                      Row(children: [
                        GhostBackButton(onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 10),
                        Text('تفاصيل السجل الطبي',
                            style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                      ]),
                      const SizedBox(height: 20),
                      Row(children: [
                        Container(
                          width: 62, height: 62,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                          ),
                          child: Center(
                            child: Image.asset(_getRecordIcon(record.specialty), width: 32, height: 32, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(record.clinicName,
                              style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                          const SizedBox(height: 3),
                          Text(record.specialty,
                              style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Image.asset(Assets.iconsCheckmarkDone, width: 12, height: 12, color: Colors.white),
                              const SizedBox(width: 5),
                              Text('مكتمل',
                                  style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                            ]),
                          ),
                        ])),
                      ]),
                    ]),
                  ),
                ),

                // ── Info chips ────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(children: [
                      _InfoChip(iconAsset: Assets.iconsTimeClock, value: record.date ?? '--', label: 'التاريخ'),
                      const SizedBox(width: 10),
                      _InfoChip(iconAsset: Assets.iconsTargetGoal, value: record.visitType ?? 'كشف', label: 'نوع الزيارة'),
                      const SizedBox(width: 10),
                      _InfoChip(iconAsset: Assets.iconsPaymentCard, value: '${record.fee ?? 0} د.ك', label: 'الرسوم', valueColor: AppColors.pPrimary),
                    ]),
                  ),
                ),

                // ── Visit details ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: _SectionCard(
                    title: 'تفاصيل الزيارة',
                    titleIconAsset: Assets.iconsMedicalRecords,
                    children: [
                      _DetailRow(iconAsset: Assets.iconsDoctorMale, label: 'الطبيب', value: record.doctorName),
                      _DetailRow(iconAsset: _getRecordIcon(record.specialty), label: 'التخصص', value: record.specialty),
                      _DetailRow(iconAsset: Assets.iconsTimeClock, label: 'التاريخ', value: record.date ?? '--'),
                      if (record.bookingRef != null)
                        _DetailRow(iconAsset: Assets.iconsNumberCode, label: 'رقم المرجع', value: record.bookingRef!),
                      // _DetailRow(iconAsset: Assets.iconsNumberCode, label: 'معرف السجل', value: '#${record.id.length > 8 ? record.id.substring(0, 8) : record.id}', isLast: true),
                    ],
                  ),
                ),

                // ── Diagnosis & Treatment ─────────────────────────────
                SliverToBoxAdapter(
                  child: _SectionCard(
                    title: 'التشخيص والعلاج',
                    titleIconAsset: Assets.iconsTargetGoal,
                    children: [
                      _DetailRow(iconAsset: Assets.iconsMedicinePills, label: 'الإجراء الطبي', value: record.procedure ?? 'كشف عام'),
                      if (record.diagnosis != null && record.diagnosis!.isNotEmpty)
                        _DetailRowMultiLine(
                          iconAsset: Assets.iconsDocumentFile,
                          label: 'التشخيص',
                          content: Text(record.diagnosis!,
                              style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text, height: 1.6)),
                        ),
                      if (record.medicines != null && record.medicines!.isNotEmpty)
                        _DetailRowMultiLine(
                          iconAsset: Assets.iconsMedicinePills,
                          label: 'الأدوية الموصوفة',
                          content: Text(record.medicines!,
                              style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text, height: 1.6)),
                        ),
                      if (record.notes != null && record.notes!.isNotEmpty)
                        _DetailRowMultiLine(
                          iconAsset: Assets.iconsDocumentFile,
                          label: 'ملاحظات إضافية',
                          content: Text(record.notes!,
                              style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text, height: 1.6)),
                        ),
                      if (record.followUp != null && record.followUp!.isNotEmpty)
                        _DetailRowMultiLine(
                          iconAsset: Assets.iconsPatientNavAppointments,
                          label: 'المتابعة',
                          isLast: true,
                          content: Text(record.followUp!,
                              style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.pPrimary)),
                        ),
                    ],
                  ),
                ),

                // ── Actions ─────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(children: [
                      Expanded(
                        child: _IconButton(
                          label: 'مشاركة',
                          iconAsset: Assets.iconsMessagesChat,
                          bg: AppColors.pLight,
                          textColor: AppColors.pPrimary,
                          onTap: () => _toast(context, 'جارٍ مشاركة السجل...'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _IconButton(
                          label: 'حجز موعد جديد',
                          iconAsset: Assets.iconsPatientNavAppointments,
                          bg: AppColors.pPrimary,
                          textColor: Colors.white,
                          onTap: () => Navigator.pushNamed(context, Routes.clinicDetails, arguments: record.clinicId),
                        ),
                      ),
                    ]),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.pPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  final String iconAsset, value, label;
  final Color? valueColor;
  const _InfoChip({required this.iconAsset, required this.value, required this.label, this.valueColor});

  @override
  Widget build(BuildContext context) => Expanded(
    child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      shadows: AppColors.cardShadowLg,
      child: Column(children: [
        Image.asset(iconAsset, width: 22, height: 22, color: AppColors.pPrimary),
        const SizedBox(height: 5),
        Text(value,
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.text),
            textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(label, style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textHint)),
      ]),
    ),
  );
}

class _SectionCard extends StatelessWidget {
  final String title, titleIconAsset;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.titleIconAsset, required this.children});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    child: AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Image.asset(titleIconAsset, width: 16, height: 16, color: AppColors.pPrimary),
          const SizedBox(width: 7),
          Text(title, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text)),
        ]),
        const SizedBox(height: 8),
        ...children,
      ]),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final String iconAsset, label, value;
  final Color? valueColor;
  final bool isLast;
  const _DetailRow({required this.iconAsset, required this.label, required this.value, this.valueColor, this.isLast = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: isLast ? null : const Border(bottom: BorderSide(color: Color(0x1A0D6E6E))),
    ),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(10)),
        child: Center(child: Image.asset(iconAsset, width: 18, height: 18, color: AppColors.pPrimary)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,  style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub)),
        Text(value,  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.text)),
      ])),
    ]),
  );
}

class _DetailRowMultiLine extends StatelessWidget {
  final String iconAsset, label;
  final Widget content;
  final bool isLast;
  const _DetailRowMultiLine({required this.iconAsset, required this.label, required this.content, this.isLast = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: isLast ? null : const Border(bottom: BorderSide(color: Color(0x1A0D6E6E))),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(10)),
        child: Center(child: Image.asset(iconAsset, width: 18, height: 18, color: AppColors.pPrimary)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub)),
        const SizedBox(height: 4),
        content,
      ])),
    ]),
  );
}

class _IconButton extends StatelessWidget {
  final String label, iconAsset;
  final Color bg, textColor;
  final VoidCallback? onTap;
  const _IconButton({required this.label, required this.iconAsset, required this.bg, required this.textColor, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(50)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Image.asset(iconAsset, width: 16, height: 16, color: textColor),
        const SizedBox(width: 7),
        Text(label, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
      ]),
    ),
  );
}

/// Attachment file chip
class _AttachmentChip extends StatelessWidget {
  final String iconAsset, title, fileName;
  final VoidCallback onTap;
  const _AttachmentChip({required this.iconAsset, required this.title, required this.fileName, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(9)),
          child: Center(child: Image.asset(iconAsset, width: 18, height: 18)),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text)),
          Text(fileName, style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textHint)),
        ]),
      ]),
    ),
  );
}