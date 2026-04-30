import 'patient_model.dart';
import 'doctor_model.dart';
import 'clinic_model.dart';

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
  final PatientModel? patient;
  final DoctorModel? doctor;
  final ClinicModel? clinic;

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
    this.patient,
    this.doctor,
    this.clinic,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    dynamic patientData = json['patient'] ?? json['patients'];
    if (patientData is List && patientData.isNotEmpty) patientData = patientData.first;

    dynamic doctorData = json['doctor'] ?? json['doctors'];
    if (doctorData is List && doctorData.isNotEmpty) doctorData = doctorData.first;

    dynamic clinicData = json['clinic'] ?? json['clinics'];
    if (clinicData is List && clinicData.isNotEmpty) clinicData = clinicData.first;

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
      patient: patientData != null ? PatientModel.fromJson(patientData) : null,
      doctor: doctorData != null ? DoctorModel.fromJson(doctorData) : null,
      clinic: clinicData != null ? ClinicModel.fromJson(clinicData) : null,
    );
  }
}
