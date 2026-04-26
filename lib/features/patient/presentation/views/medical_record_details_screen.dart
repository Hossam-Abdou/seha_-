// lib/features/patient/presentation/screens/medical_record_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../model/mdeical_record_model.dart';
import 'package:untitled7/generated/assets.dart';


class MedicalRecordDetailScreen extends StatelessWidget {
  final MedicalRecordModel record;
  const MedicalRecordDetailScreen({super.key, required this.record});

  // ── map RecordType → asset path ───────────────────────────────────────────
  static String _typeAsset(RecordType t) {
    switch (t) {
      case RecordType.dental:  return Assets.iconsDentalDentistry;
      case RecordType.cardio:  return Assets.iconsHeartCardiology;
      case RecordType.general: return Assets.iconsGeneralMedicine;
    }
  }

  // ── map attachment title → asset path ────────────────────────────────────
  static String _attachmentAsset(String title) {
    if (title.contains('أشعة') || title.contains('X-Ray') || title.contains('قبل وبعد')) {
      return Assets.iconsLaboratoryTests;
    }
    if (title.contains('وصفة') || title.contains('دواء')) {
      return Assets.iconsMedicinePills;
    }
    if (title.contains('مخطط') || title.contains('ECG')) {
      return Assets.iconsStatsChart;
    }
    if (title.contains('تحاليل') || title.contains('دم')) {
      return Assets.iconsLaboratoryTests;
    }
    // default: document / report
    return Assets.iconsDocumentFile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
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
                  // clinic type icon
                  Container(
                    width: 62, height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: Center(
                      child: Image.asset(_typeAsset(record.type), width: 32, height: 32),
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
                    // completed badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Image.asset(Assets.iconsCheckmarkDone, width: 12, height: 12),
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

          // ── Floating info chips ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),
              child: Row(children: [
                _InfoChip(iconAsset: Assets.iconsTimeClock,   value: record.date.split('،').last.trim(), label: 'التاريخ'),
                const SizedBox(width: 10),
                _InfoChip(iconAsset: Assets.iconsPatientNavAppointments, value: record.time, label: 'الوقت'),
                const SizedBox(width: 10),
                _InfoChip(iconAsset: Assets.iconsPaymentCard, value: record.fee, label: 'الرسوم', valueColor: AppColors.pPrimary),
              ]),
            ),
          ),

          // ── Visit details card ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              title: 'تفاصيل الزيارة',
              titleIconAsset: Assets.iconsMedicalRecords,
              children: [
                _DetailRow(iconAsset: Assets.iconsDoctorMale,             label: 'الطبيب',        value: record.doctorName),
                _DetailRow(iconAsset: _typeAsset(record.type),                    label: 'التخصص',        value: record.specialty),
                _DetailRow(iconAsset: Assets.iconsTimeClock,              label: 'تاريخ الزيارة', value: record.date),
                _DetailRow(iconAsset: Assets.iconsPatientNavAppointments,label: 'وقت الموعد',    value: record.time),
                _DetailRow(iconAsset: Assets.iconsNumberCode,             label: 'رقم الحجز',     value: record.bookingRef, isLast: true),
              ],
            ),
          ),

          // ── Diagnosis & treatment card ─────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              title: 'التشخيص والعلاج',
              titleIconAsset: Assets.iconsTargetGoal,
              children: [
                _DetailRow(iconAsset: Assets.iconsMedicinePills, label: 'الإجراء الطبي', value: record.procedure),
                // doctor notes (multiline)
                _DetailRowMultiLine(
                  iconAsset: Assets.iconsDocumentFile,
                  label: 'ملاحظات الطبيب',
                  content: Text(record.doctorNotes,
                      style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text, height: 1.6)),
                ),
                // medications (multiline)
                _DetailRowMultiLine(
                  iconAsset: Assets.iconsMedicinePills,
                  label: 'الأدوية الموصوفة',
                  content: Text(record.medications,
                      style: GoogleFonts.cairo(fontSize: 13, color: AppColors.text, height: 1.6)),
                ),
                // follow-up
                _DetailRowMultiLine(
                  iconAsset: Assets.iconsPatientNavAppointments,
                  label: 'موعد المتابعة',
                  isLast: true,
                  content: Text(record.followUp,
                      style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.pPrimary)),
                ),
              ],
            ),
          ),

          // ── Payment card ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              title: 'تفاصيل الدفع',
              titleIconAsset: Assets.iconsPaymentCard,
              children: [
                _DetailRow(iconAsset: Assets.iconsPriceMoney,  label: 'رسوم الزيارة', value: record.fee, valueColor: AppColors.pPrimary),
                _DetailRow(iconAsset: Assets.iconsCheckmarkDone, label: 'حالة الدفع', value: 'تم الدفع ✓ (KNET)', valueColor: AppColors.green),
                _DetailRowWithAction(
                  iconAsset: Assets.iconsDocumentFile,
                  label: 'الفاتورة',
                  value: 'متاحة للتحميل',
                  isLast: true,
                  action: GestureDetector(
                    onTap: () => _toast(context, 'جارٍ تحميل الفاتورة...'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(50)),
                      child: Text('تحميل',
                          style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.pPrimary)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Attachments card ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Image.asset(Assets.iconsMedicalRecords, width: 18, height: 18, color: AppColors.pPrimary),
                    const SizedBox(width: 8),
                    Text('المرفقات والنتائج',
                        style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text)),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10, runSpacing: 10,
                    children: record.attachments.map((a) => _AttachmentChip(
                      title:     a.title,
                      fileName:  a.fileName,
                      iconAsset: _attachmentAsset(a.title),
                      onTap: () => _toast(context, 'جارٍ فتح ${a.fileName}...'),
                    )).toList(),
                  ),
                ]),
              ),
            ),
          ),

          // ── Action buttons ─────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                    label: 'حجز متابعة',
                    iconAsset: Assets.iconsPatientNavAppointments,
                    bg: AppColors.pPrimary,
                    textColor: Colors.white,
                    onTap: () => Navigator.pushNamed(context, Routes.clinicDetails, arguments: record.clinicName),
                  ),
                ),
              ]),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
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
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Floating chip under hero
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

/// Section card with title row
class _SectionCard extends StatelessWidget {
  final String title, titleIconAsset;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.titleIconAsset, required this.children});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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

/// Single-value detail row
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
        child: Center(child: Image.asset(iconAsset, width: 18, height: 18)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,  style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub)),
        Text(value,  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.text)),
      ])),
    ]),
  );
}

/// Multi-line detail row (notes, medications)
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
        child: Center(child: Image.asset(iconAsset, width: 18, height: 18)),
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

/// Row with an action widget (e.g. download button)
class _DetailRowWithAction extends StatelessWidget {
  final String iconAsset, label, value;
  final Widget action;
  final bool isLast;
  const _DetailRowWithAction({required this.iconAsset, required this.label, required this.value, required this.action, this.isLast = false});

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
        child: Center(child: Image.asset(iconAsset, width: 18, height: 18)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub)),
        Text(value,  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
      ])),
      action,
    ]),
  );
}

/// Button with PNG icon + label — replaces AppButton when icon is needed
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