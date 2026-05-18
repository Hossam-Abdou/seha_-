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
  /// Upcoming appointments fetched specifically from the home API.
  /// Kept separate from [appointments] so it is never overwritten by
  /// fetchAppointments() (which fetches all statuses for the Appointments tab).
  final List<AppointmentModel>? upcomingAppointments;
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
  final Map<String, dynamic>? clinicStats;

  PatientLoaded({
    this.specialties,
    this.clinics,
    this.doctors,
    this.appointments,
    this.upcomingAppointments,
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
    this.clinicStats,
  });

  PatientLoaded copyWith({
    List<SpecialtyModel>? specialties,
    List<ClinicModel>? clinics,
    List<DoctorModel>? doctors,
    List<AppointmentModel>? appointments,
    List<AppointmentModel>? upcomingAppointments,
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
    Map<String, dynamic>? clinicStats,
  }) {
    return PatientLoaded(
      specialties: specialties ?? this.specialties,
      clinics: clinics ?? this.clinics,
      doctors: doctors ?? this.doctors,
      appointments: appointments ?? this.appointments,
      upcomingAppointments: upcomingAppointments ?? this.upcomingAppointments,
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
      clinicStats: clinicStats ?? this.clinicStats,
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
          upcomingAppointments: state.upcomingAppointments,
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
          clinicStats: state.clinicStats,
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
          upcomingAppointments: state.upcomingAppointments,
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
          clinicStats: state.clinicStats,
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
          upcomingAppointments: state.upcomingAppointments,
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
          clinicStats: state.clinicStats,
        );
}
