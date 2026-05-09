import 'clinic_model.dart';
import 'doctor_model.dart';

class MedicalRecordModel {
  final String id;
  final String patientId;
  final String clinicId;
  final String? doctorId;
  final String? appointmentId;
  final String? bookingRef;
  final String? diagnosis;
  final String? medicines;
  final String? procedure;
  final String? notes;
  final String? visitType;
  final String? followUp;
  final double? fee;
  final String? date;
  final ClinicModel? clinic;
  final DoctorModel? doctor;

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.clinicId,
    this.doctorId,
    this.appointmentId,
    this.bookingRef,
    this.diagnosis,
    this.medicines,
    this.procedure,
    this.notes,
    this.visitType,
    this.followUp,
    this.fee,
    this.date,
    this.clinic,
    this.doctor,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    dynamic clinicData = json['clinic'] ?? json['clinics'];
    if (clinicData is List && clinicData.isNotEmpty) clinicData = clinicData.first;

    dynamic doctorData = json['doctor'] ?? json['doctors'] ?? json['appointment']?['doctor'];
    if (doctorData is List && doctorData.isNotEmpty) doctorData = doctorData.first;

    return MedicalRecordModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      clinicId: json['clinic_id']?.toString() ?? '',
      doctorId: json['doctor_id']?.toString(),
      appointmentId: json['appointment_id']?.toString(),
      bookingRef: json['booking_ref']?.toString() ?? json['appointment']?['booking_ref']?.toString(),
      diagnosis: json['diagnosis'],
      medicines: json['medicines'],
      procedure: json['procedure'],
      notes: json['notes'],
      visitType: json['visit_type'],
      followUp: json['follow_up'],
      fee: json['fee'] != null ? double.tryParse(json['fee'].toString()) : null,
      date: json['date'],
      clinic: clinicData != null ? ClinicModel.fromJson(clinicData) : null,
      doctor: doctorData != null ? DoctorModel.fromJson(doctorData) : null,
    );
  }

  MedicalRecordModel copyWith({
    String? id,
    String? patientId,
    String? clinicId,
    String? doctorId,
    String? appointmentId,
    String? bookingRef,
    String? diagnosis,
    String? medicines,
    String? procedure,
    String? notes,
    String? visitType,
    String? followUp,
    double? fee,
    String? date,
    ClinicModel? clinic,
    DoctorModel? doctor,
  }) {
    return MedicalRecordModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      clinicId: clinicId ?? this.clinicId,
      doctorId: doctorId ?? this.doctorId,
      appointmentId: appointmentId ?? this.appointmentId,
      bookingRef: bookingRef ?? this.bookingRef,
      diagnosis: diagnosis ?? this.diagnosis,
      medicines: medicines ?? this.medicines,
      procedure: procedure ?? this.procedure,
      notes: notes ?? this.notes,
      visitType: visitType ?? this.visitType,
      followUp: followUp ?? this.followUp,
      fee: fee ?? this.fee,
      date: date ?? this.date,
      clinic: clinic ?? this.clinic,
      doctor: doctor ?? this.doctor,
    );
  }

  // UI Helpers
  String get clinicName => clinic?.name ?? 'عيادة';
  String get doctorName => doctor?.name ?? 'طبيب';
  String get specialty => clinic?.specialty?.name ?? doctor?.specialty?.name ?? 'عام';
}
