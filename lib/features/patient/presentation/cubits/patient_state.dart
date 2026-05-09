part of 'patient_cubit.dart';

abstract class PatientState {}

class PatientInitial extends PatientState {}

class PatientLoading extends PatientState {}

class PatientLoaded extends PatientState {
  final List<SpecialtyModel>? specialties;
  final List<ClinicModel>? clinics;
  final List<ClinicModel>? filteredClinics;
  final List<DoctorModel>? doctors;
  final List<AppointmentModel>? appointments;
  final List<MedicalRecordModel>? medicalRecords;
  final PatientModel? profile;
  final ClinicModel? selectedClinic;
  final List<String>? availableSlots;
  final bool? isClinicLoading;
  final bool? isSlotsLoading;
  final Map<String, dynamic>? stats;
  final bool? isRecordsLoading;
  final bool? isRecordDetailLoading;
  final MedicalRecordModel? selectedRecord;
  final bool? isAppointmentsLoading;
  final bool? isApptDetailLoading;
  final AppointmentModel? selectedAppointment;

  PatientLoaded({
    this.specialties,
    this.clinics,
    this.doctors,
    this.appointments,
    this.medicalRecords,
    this.profile,
    this.selectedClinic,
    this.availableSlots,
    this.isClinicLoading,
    this.isSlotsLoading,
    this.filteredClinics,
    this.stats,
    this.isRecordsLoading,
    this.isRecordDetailLoading,
    this.selectedRecord,
    this.isAppointmentsLoading,
    this.isApptDetailLoading,
    this.selectedAppointment,
  });

  PatientLoaded copyWith({
    List<SpecialtyModel>? specialties,
    List<ClinicModel>? clinics,
    List<DoctorModel>? doctors,
    List<AppointmentModel>? appointments,
    List<MedicalRecordModel>? medicalRecords,
    PatientModel? profile,
    ClinicModel? selectedClinic,
    List<String>? availableSlots,
    bool? isClinicLoading,
    bool? isSlotsLoading,
    List<ClinicModel>? filteredClinics,
    Map<String, dynamic>? stats,
    bool? isRecordsLoading,
    bool? isRecordDetailLoading,
    MedicalRecordModel? selectedRecord,
    bool? isAppointmentsLoading,
    bool? isApptDetailLoading,
    AppointmentModel? selectedAppointment,
  }) {
    return PatientLoaded(
      specialties: specialties ?? this.specialties,
      clinics: clinics ?? this.clinics,
      doctors: doctors ?? this.doctors,
      appointments: appointments ?? this.appointments,
      medicalRecords: medicalRecords ?? this.medicalRecords,
      profile: profile ?? this.profile,
      selectedClinic: selectedClinic ?? this.selectedClinic,
      availableSlots: availableSlots ?? this.availableSlots,
      isClinicLoading: isClinicLoading ?? this.isClinicLoading,
      isSlotsLoading: isSlotsLoading ?? this.isSlotsLoading,
      filteredClinics: filteredClinics ?? this.filteredClinics,
      stats: stats ?? this.stats,
      isRecordsLoading: isRecordsLoading ?? this.isRecordsLoading,
      isRecordDetailLoading: isRecordDetailLoading ?? this.isRecordDetailLoading,
      selectedRecord: selectedRecord ?? this.selectedRecord,
      isAppointmentsLoading: isAppointmentsLoading ?? this.isAppointmentsLoading,
      isApptDetailLoading: isApptDetailLoading ?? this.isApptDetailLoading,
      selectedAppointment: selectedAppointment ?? this.selectedAppointment,
    );
  }
}

class PatientActionSuccess extends PatientLoaded {
  final String message;
  PatientActionSuccess(this.message, PatientLoaded state)
      : super(
          specialties: state.specialties,
          clinics: state.clinics,
          filteredClinics: state.filteredClinics,
          doctors: state.doctors,
          appointments: state.appointments,
          medicalRecords: state.medicalRecords,
          profile: state.profile,
          selectedClinic: state.selectedClinic,
          availableSlots: state.availableSlots,
          isClinicLoading: state.isClinicLoading,
          isSlotsLoading: state.isSlotsLoading,
          stats: state.stats,
          isRecordsLoading: state.isRecordsLoading,
          isRecordDetailLoading: state.isRecordDetailLoading,
          selectedRecord: state.selectedRecord,
          isAppointmentsLoading: state.isAppointmentsLoading,
          isApptDetailLoading: state.isApptDetailLoading,
          selectedAppointment: state.selectedAppointment,
        );
}

class PatientBookingSuccess extends PatientLoaded {
  final String appointmentId;
  PatientBookingSuccess(this.appointmentId, PatientLoaded state)
      : super(
          specialties: state.specialties,
          clinics: state.clinics,
          filteredClinics: state.filteredClinics,
          doctors: state.doctors,
          appointments: state.appointments,
          medicalRecords: state.medicalRecords,
          profile: state.profile,
          selectedClinic: state.selectedClinic,
          availableSlots: state.availableSlots,
          isClinicLoading: state.isClinicLoading,
          isSlotsLoading: state.isSlotsLoading,
          stats: state.stats,
          isRecordsLoading: state.isRecordsLoading,
          isRecordDetailLoading: state.isRecordDetailLoading,
          selectedRecord: state.selectedRecord,
          isAppointmentsLoading: state.isAppointmentsLoading,
          isApptDetailLoading: state.isApptDetailLoading,
          selectedAppointment: state.selectedAppointment,
        );
}

class PatientError extends PatientState {
  final String message;
  PatientError(this.message);
}

class PatientActionError extends PatientLoaded {
  final String message;
  PatientActionError(this.message, PatientLoaded state)
      : super(
          specialties: state.specialties,
          clinics: state.clinics,
          filteredClinics: state.filteredClinics,
          doctors: state.doctors,
          appointments: state.appointments,
          medicalRecords: state.medicalRecords,
          profile: state.profile,
          selectedClinic: state.selectedClinic,
          availableSlots: state.availableSlots,
          isClinicLoading: state.isClinicLoading,
          isSlotsLoading: state.isSlotsLoading,
          stats: state.stats,
          isRecordsLoading: state.isRecordsLoading,
          isRecordDetailLoading: state.isRecordDetailLoading,
          selectedRecord: state.selectedRecord,
          isAppointmentsLoading: state.isAppointmentsLoading,
          isApptDetailLoading: state.isApptDetailLoading,
          selectedAppointment: state.selectedAppointment,
        );
}
