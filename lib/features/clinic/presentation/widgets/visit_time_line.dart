import 'package:flutter/material.dart';

import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/medical_record_model.dart';

class VisitTimelineItem extends StatelessWidget {
  final MedicalRecordModel record;
  final bool isLast;
  const VisitTimelineItem({required this.record, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final visitType = record.visitType ?? 'كشف';
    final Color dotColor = switch (visitType) {
      'كشف' => AppColors.cPrimary,
      'متابعة' => AppColors.green,
      'إجراء' => AppColors.amber,
      _ => AppColors.cPrimary,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Content Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 16, 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cPrimary.withOpacity(0.1), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end, // Align text to the right
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 10, color: AppColors.textHint),
                        Row(children: [
                          Text(record.date ?? '', style: AppTextStyles.caption.copyWith(color: AppColors.textHint, fontSize: 14)),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: dotColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(visitType, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: dotColor)),
                          ),
                        ]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(record.diagnosis ?? 'لا يوجد تشخيص',
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
                    const SizedBox(height: 6),
                    Text('${record.fee ?? 0} د.ك 💰',
                        style: TextStyle(fontFamily: 'Cairo', color: AppColors.textHint, fontSize: 14, fontWeight: FontWeight.w600)),

                    if (record.procedure != null && record.procedure!.isNotEmpty) ...[
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: AppColors.bg)),
                      _VisitInfoRow(icon: '⚕️', label: 'الإجراء', value: record.procedure!),
                    ],
                    if (record.medicines != null && record.medicines!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _VisitInfoRow(icon: '💊', label: 'الأدوية', value: record.medicines!, isMedicine: true),
                    ],
                    if (record.notes != null && record.notes!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _VisitInfoRow(icon: '📝', label: 'الملاحظات', value: record.notes!),
                    ],
                    if (record.followUp != null && record.followUp!.isNotEmpty) ...[
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: AppColors.bg)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(record.followUp!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.cPrimary, fontWeight: FontWeight.w900)),
                          const SizedBox(width: 6),
                          Text(':المتابعة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textHint)),
                          const SizedBox(width: 4),
                          const Icon(Icons.calendar_month_outlined, size: 14, color: AppColors.textHint),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Timeline indicator (Right Side for RTL)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotColor, width: 6),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: AppColors.border.withOpacity(0.5)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitInfoRow extends StatelessWidget {
  final String icon;
  final String label, value;
  final bool isMedicine;
  const _VisitInfoRow({required this.icon, required this.label, required this.value, this.isMedicine = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textHint, fontWeight: FontWeight.w700)),
            const SizedBox(width: 6),
            Text(icon, style: const TextStyle(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        if (isMedicine)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: AppColors.cPrimary.withOpacity(0.05), borderRadius: BorderRadius.circular(20)),
            child: Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.cPrimary, fontWeight: FontWeight.w900)),
          )
        else
          Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, color: AppColors.textSub, height: 1.4)),
      ],
    );
  }
}