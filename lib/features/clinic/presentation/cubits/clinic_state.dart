part of 'clinic_cubit.dart';

abstract class ClinicState {}

class ClinicInitial extends ClinicState {}

class ClinicLoading extends ClinicState {
  final ClinicHomeModel? homeData;
  ClinicLoading({this.homeData});
}

class ClinicLoaded extends ClinicState {
  final Map<String, dynamic>? stats;
  final List<AppointmentModel>? appointments;
  final List<PatientModel>? patients;
  final List<DoctorModel>? doctors;
  final PatientModel? patientDetails;
  final List<MedicalRecordModel>? patientMedicalRecords;
  final List<AppointmentModel>? patientAppointments;
  final Map<String, dynamic>? patientSummary;
  final ClinicModel? profile;
  final ClinicHomeModel? homeData;
  final List<SpecialtyModel>? specialties;

  ClinicLoaded({
    this.stats,
    this.appointments,
    this.patients,
    this.doctors,
    this.patientDetails,
    this.patientMedicalRecords,
    this.patientAppointments,
    this.patientSummary,
    this.profile,
    this.homeData,
    this.specialties,
  });

  ClinicLoaded copyWith({
    Map<String, dynamic>? stats,
    List<AppointmentModel>? appointments,
    List<PatientModel>? patients,
    List<DoctorModel>? doctors,
    PatientModel? patientDetails,
    List<MedicalRecordModel>? patientMedicalRecords,
    List<AppointmentModel>? patientAppointments,
    Map<String, dynamic>? patientSummary,
    ClinicModel? profile,
    ClinicHomeModel? homeData,
    List<SpecialtyModel>? specialties,
  }) {
    return ClinicLoaded(
      stats: stats ?? this.stats,
      appointments: appointments ?? this.appointments,
      patients: patients ?? this.patients,
      doctors: doctors ?? this.doctors,
      patientDetails: patientDetails ?? this.patientDetails,
      patientMedicalRecords: patientMedicalRecords ?? this.patientMedicalRecords,
      patientAppointments: patientAppointments ?? this.patientAppointments,
      patientSummary: patientSummary ?? this.patientSummary,
      profile: profile ?? this.profile,
      homeData: homeData ?? this.homeData,
      specialties: specialties ?? this.specialties,
    );
  }
}

class ClinicActionSuccess extends ClinicState {
  final String message;
  ClinicActionSuccess(this.message);
}

class ClinicError extends ClinicState {
  final String message;
  final ClinicHomeModel? homeData;
  ClinicError(this.message, {this.homeData});
}
