import 'patient_model.dart';
import 'doctor_model.dart';
import 'clinic_model.dart';
import 'medical_record_model.dart';

class AppointmentModel {
  final String id;
  final String? patientId;
  final String? clinicId;
  final String? doctorId;
  final String date;
  final String time;
  final String status;
  final String? notes;
  final String? bookingRef;
  final String? visitType;
  final PatientModel? patient;
  final DoctorModel? doctor;
  final ClinicModel? clinic;
  final MedicalRecordModel? medicalRecord;

  AppointmentModel({
    required this.id,
    this.patientId,
    this.clinicId,
    this.doctorId,
    required this.date,
    required this.time,
    required this.status,
    this.notes,
    this.bookingRef,
    this.visitType,
    this.patient,
    this.doctor,
    this.clinic,
    this.medicalRecord,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    dynamic patientData = json['patient'] ?? json['patients'];
    if (patientData is List && patientData.isNotEmpty) patientData = patientData.first;

    dynamic doctorData = json['doctor'] ?? json['doctors'];
    if (doctorData is List && doctorData.isNotEmpty) doctorData = doctorData.first;

    dynamic clinicData = json['clinic'] ?? json['clinics'];
    if (clinicData is List && clinicData.isNotEmpty) clinicData = clinicData.first;

    final medicalRecordData = json['medical_record'];
    
    // Extract visit type name
    String? vType;
    if (json['visit_type'] != null) {
      if (json['visit_type'] is Map) {
        vType = json['visit_type']['name'];
      } else {
        vType = json['visit_type'].toString();
      }
    }

    return AppointmentModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString(),
      clinicId: json['clinic_id']?.toString(),
      doctorId: json['doctor_id']?.toString(),
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      bookingRef: json['booking_ref'],
      visitType: vType,
      patient: patientData != null ? PatientModel.fromJson(patientData) : null,
      doctor: doctorData != null ? DoctorModel.fromJson(doctorData) : null,
      clinic: clinicData != null ? ClinicModel.fromJson(clinicData) : null,
      medicalRecord: medicalRecordData != null
          ? MedicalRecordModel.fromJson(medicalRecordData)
          : null,
    );
  }

  AppointmentModel copyWith({
    String? id,
    String? patientId,
    String? clinicId,
    String? doctorId,
    String? date,
    String? time,
    String? status,
    String? notes,
    String? bookingRef,
    String? visitType,
    PatientModel? patient,
    DoctorModel? doctor,
    ClinicModel? clinic,
    MedicalRecordModel? medicalRecord,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      clinicId: clinicId ?? this.clinicId,
      doctorId: doctorId ?? this.doctorId,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      bookingRef: bookingRef ?? this.bookingRef,
      visitType: visitType ?? this.visitType,
      patient: patient ?? this.patient,
      doctor: doctor ?? this.doctor,
      clinic: clinic ?? this.clinic,
      medicalRecord: medicalRecord ?? this.medicalRecord,
    );
  }
}