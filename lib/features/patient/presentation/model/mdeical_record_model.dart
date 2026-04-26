// lib/features/patient/data/models/medical_record_model.dart

import 'package:flutter/material.dart';

enum RecordType { dental, cardio, general }

class MedicalRecordModel {
  final String id;
  final String clinicName;
  final String doctorName;
  final String specialty;
  final String date;
  final String time;
  final String procedure;
  final String fee;
  final String bookingRef;
  final RecordType type;
  final String doctorNotes;
  final String medications;
  final String followUp;
  final List<AttachmentModel> attachments;

  const MedicalRecordModel({
    required this.id,
    required this.clinicName,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.procedure,
    required this.fee,
    required this.bookingRef,
    required this.type,
    required this.doctorNotes,
    required this.medications,
    required this.followUp,
    required this.attachments,
  });

  String get typeIcon {
    switch (type) {
      case RecordType.dental:  return '🦷';
      case RecordType.cardio:  return '🫀';
      case RecordType.general: return '🩺';
    }
  }

  Color get iconBg {
    switch (type) {
      case RecordType.dental:  return const Color(0xFFE6F7F5);
      case RecordType.cardio:  return const Color(0xFFEFF6FF);
      case RecordType.general: return const Color(0xFFF0FDF4);
    }
  }
}

class AttachmentModel {
  final String icon;
  final String title;
  final String fileName;
  const AttachmentModel({required this.icon, required this.title, required this.fileName});
}

// ── Sample data ────────────────────────────────────────────────────────────
final kMedicalRecords = [
  const MedicalRecordModel(
    id: 'rec-001',
    clinicName: 'عيادة الشفاء التخصصية',
    doctorName: 'د. سالم العتيبي',
    specialty: 'أسنان تجميلية',
    date: 'الأحد، 6 أبريل 2026',
    time: '10:00 ص',
    procedure: 'حشو ضرسي + تنظيف الأسنان',
    fee: '5.000 د.ك',
    bookingRef: '#MW-2026-0847',
    type: RecordType.dental,
    doctorNotes: 'تم إجراء الحشو بنجاح. يُنصح بتجنب الأطعمة الصلبة لمدة 24 ساعة والاهتمام بنظافة الأسنان يومياً.',
    medications: 'مسكن ألم × 3 أيام\nغسول فم مطهّر × أسبوع',
    followUp: 'بعد شهر للمراجعة',
    attachments: [
      AttachmentModel(icon: '🦷', title: 'صورة الأشعة',   fileName: 'X-Ray.pdf'),
      AttachmentModel(icon: '📋', title: 'تقرير الطبيب',  fileName: 'Report.pdf'),
      AttachmentModel(icon: '💊', title: 'وصفة الدواء',   fileName: 'Prescription.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-002',
    clinicName: 'مركز الخليج للقلب',
    doctorName: 'د. محمد الفضلي',
    specialty: 'قلب وأوعية دموية',
    date: 'الاثنين، 7 أبريل 2026',
    time: '2:30 م',
    procedure: 'مخطط قلب + تحليل دم شامل',
    fee: '7.000 د.ك',
    bookingRef: '#MW-2026-0848',
    type: RecordType.cardio,
    doctorNotes: 'نتائج مخطط القلب طبيعية. يُنصح بالمتابعة الدورية كل 6 أشهر.',
    medications: 'أسبرين 100mg يومياً',
    followUp: 'بعد 6 أشهر',
    attachments: [
      AttachmentModel(icon: '📊', title: 'مخطط القلب',    fileName: 'ECG.pdf'),
      AttachmentModel(icon: '🩸', title: 'نتائج التحاليل', fileName: 'BloodTest.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-003',
    clinicName: 'عيادة الشفاء التخصصية',
    doctorName: 'د. سالم العتيبي',
    specialty: 'أسنان تجميلية',
    date: 'السبت، 15 مارس 2026',
    time: '11:00 ص',
    procedure: 'خلع ضرس العقل + مضادات حيوية',
    fee: '5.000 د.ك',
    bookingRef: '#MW-2026-0801',
    type: RecordType.dental,
    doctorNotes: 'تم الخلع بنجاح تحت تخدير موضعي. تجنب التدخين والمشروبات الساخنة لـ 48 ساعة.',
    medications: 'أموكسيسيلين 500mg × 5 أيام\nمسكن ألم عند الحاجة',
    followUp: 'بعد أسبوع لمتابعة التئام الجرح',
    attachments: [
      AttachmentModel(icon: '🦷', title: 'صورة الأشعة',  fileName: 'X-Ray.pdf'),
      AttachmentModel(icon: '💊', title: 'وصفة الدواء',  fileName: 'Prescription.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-004',
    clinicName: 'مستشفى الأمل العام',
    doctorName: 'د. فيصل الراشد',
    specialty: 'طب عام',
    date: 'الخميس، 20 نوفمبر 2025',
    time: '9:30 ص',
    procedure: 'كشف دوري + فحص ضغط الدم',
    fee: '3.000 د.ك',
    bookingRef: '#MW-2025-0744',
    type: RecordType.general,
    doctorNotes: 'الحالة الصحية العامة جيدة. ضغط الدم ضمن الحدود الطبيعية.',
    medications: 'لا توجد أدوية',
    followUp: 'الفحص الدوري القادم بعد 6 أشهر',
    attachments: [
      AttachmentModel(icon: '📋', title: 'تقرير الفحص',  fileName: 'Report.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-005',
    clinicName: 'عيادة الشفاء التخصصية',
    doctorName: 'د. سالم العتيبي',
    specialty: 'أسنان تجميلية',
    date: 'الاثنين، 3 مارس 2025',
    time: '10:00 ص',
    procedure: 'تركيب تاج خزفي على الضرس',
    fee: '8.000 د.ك',
    bookingRef: '#MW-2025-0612',
    type: RecordType.dental,
    doctorNotes: 'تم تركيب التاج بنجاح. المراجعة بعد أسبوعين للتأكد من الملاءمة.',
    medications: 'مسكن ألم عند الحاجة فقط',
    followUp: 'بعد أسبوعين',
    attachments: [
      AttachmentModel(icon: '🦷', title: 'صورة قبل وبعد', fileName: 'Before-After.pdf'),
      AttachmentModel(icon: '📋', title: 'تقرير الطبيب',  fileName: 'Report.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-006',
    clinicName: 'مركز الخليج للقلب',
    doctorName: 'د. محمد الفضلي',
    specialty: 'قلب وأوعية دموية',
    date: 'الأربعاء، 15 يناير 2025',
    time: '3:00 م',
    procedure: 'فحص كهربائية القلب + ضغط الدم',
    fee: '7.000 د.ك',
    bookingRef: '#MW-2025-0540',
    type: RecordType.cardio,
    doctorNotes: 'لا توجد علامات غير طبيعية. يُنصح بممارسة الرياضة الخفيفة يومياً.',
    medications: 'لا توجد أدوية',
    followUp: 'الفحص الدوري بعد 6 أشهر',
    attachments: [
      AttachmentModel(icon: '📊', title: 'مخطط القلب', fileName: 'ECG.pdf'),
    ],
  ),
  const MedicalRecordModel(
    id: 'rec-007',
    clinicName: 'مستشفى الأمل العام',
    doctorName: 'د. فيصل الراشد',
    specialty: 'طب عام',
    date: 'الخميس، 2 يناير 2025',
    time: '9:00 ص',
    procedure: 'فحوصات دورية شاملة',
    fee: '3.000 د.ك',
    bookingRef: '#MW-2025-0501',
    type: RecordType.general,
    doctorNotes: 'الفحوصات الشاملة طبيعية. استمر في نمط الحياة الصحي.',
    medications: 'فيتامين D × 3 أشهر',
    followUp: 'الفحص الدوري القادم بعد عام',
    attachments: [
      AttachmentModel(icon: '📋', title: 'تقرير الفحص الشامل', fileName: 'FullReport.pdf'),
      AttachmentModel(icon: '🩸', title: 'نتائج التحاليل',     fileName: 'BloodTest.pdf'),
    ],
  ),
];