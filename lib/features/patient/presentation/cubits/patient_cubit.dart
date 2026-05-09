import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../data/models/specialty_model.dart';
import '../../../../data/models/clinic_model.dart';
import '../../../../data/models/doctor_model.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/medical_record_model.dart';
import '../../../../data/models/patient_model.dart';

part 'patient_state.dart';

class PatientCubit extends Cubit<PatientState> {
  final ApiService _apiService;

  PatientCubit({ApiService? apiService}) 
      : _apiService = apiService ?? ApiService.instance, 
        super(PatientInitial());

  PatientLoaded _getCurrentData() {
    if (state is PatientLoaded) {
      return state as PatientLoaded;
    }
    return PatientLoaded();
  }

  List<MedicalRecordModel> _enrichRecords(List<MedicalRecordModel> records) {
    final clinics = _getCurrentData().clinics ?? [];
    final doctors = _getCurrentData().doctors ?? [];
    
    return records.map((rec) {
      var enriched = rec;
      if (rec.clinic == null && rec.clinicId.isNotEmpty) {
        try {
          final c = clinics.firstWhere((c) => c.id == rec.clinicId);
          enriched = enriched.copyWith(clinic: c);
        } catch (_) {}
      }
      if (rec.doctor == null && rec.doctorId != null && rec.doctorId!.isNotEmpty) {
        try {
          final d = doctors.firstWhere((d) => d.id == rec.doctorId);
          enriched = enriched.copyWith(doctor: d);
        } catch (_) {}
      }
      return enriched;
    }).toList();
  }

  Future<void> fetchHomeData(String patientId) async {
    emit(PatientLoading());
    print('PatientCubit: Starting fetchHomeData for $patientId');

    PatientModel? profile;
    Map<String, dynamic>? stats;
    List<AppointmentModel> upcomingAppointments = [];
    List<SpecialtyModel> specialties = [];
    List<ClinicModel> clinics = [];
    
    String errorLog = "";

    // 1. Fetch Home Data (Profile, Stats, Upcoming Appts)
    try {
      final response = await _apiService.getPatientHome(patientId);
      print('PatientCubit: Home response: $response');
      if (response is Map<String, dynamic>) {
        if (response['patient'] != null) {
          profile = PatientModel.fromJson(response['patient']);
        }
        stats = response['stats'];
        if (response['upcoming_appointments'] is List) {
          upcomingAppointments = (response['upcoming_appointments'] as List)
              .map((e) => AppointmentModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      print('PatientCubit: Home API Error: $e');
      errorLog += "Home API Error: $e | ";
      
      // Fallback: If home API fails, try to fetch profile at least
      try {
        final profileResponse = await _apiService.getPatientProfile(patientId);
        if (profileResponse is Map<String, dynamic>) {
          profile = PatientModel.fromJson(profileResponse);
        }
      } catch (innerE) {
        errorLog += "Profile Fallback Error: $innerE | ";
      }
    }

    // 2. Fetch Specialties
    try {
      final response = await _apiService.getSpecialties();
      if (response is List) {
        specialties = response.map((e) => SpecialtyModel.fromJson(e)).toList();
      }
    } catch (e) {
      errorLog += "Specialties Error: $e | ";
    }

    // 3. Fetch Clinics
    try {
      final response = await _apiService.getClinics();
      if (response is List) {
        clinics = response.map((e) => ClinicModel.fromJson(e)).toList();
      }
    } catch (e) {
      errorLog += "Clinics Error: $e | ";
    }

    if (profile == null && specialties.isEmpty && clinics.isEmpty) {
      emit(PatientError("فشل في تحميل بيانات الصفحة الرئيسية. الأخطاء: $errorLog"));
    } else {
      emit(PatientLoaded(
        profile: profile,
        stats: stats,
        appointments: upcomingAppointments,
        specialties: specialties,
        clinics: clinics,
      ));
      
      if (errorLog.isNotEmpty) {
        print('PatientCubit: Partially loaded with errors: $errorLog');
      }
    }
  }
  Future<void> fetchSpecialties() async {
    final currentLoadedState = _getCurrentData();
    emit(PatientLoading());
    try {
      final response = await _apiService.getSpecialties();
      if (response is List) {
        final specialties = response.map((e) => SpecialtyModel.fromJson(e)).toList();
        emit(currentLoadedState.copyWith(specialties: specialties));
      } else {
        emit(PatientError('تنسيق بيانات التخصصات غير صحيح'));
      }
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحميل التخصصات'));
    }
  }

  Future<void> fetchClinics({String? specialty, String? search, String? specialtyId}) async {
    final currentLoadedState = _getCurrentData();
    emit(PatientLoading());
    try {
      final response = await _apiService.getClinics(specialty: specialty, search: search, specialtyId: specialtyId);
      if (response is List) {
        final clinics = response.map((e) => ClinicModel.fromJson(e)).toList();
        emit(currentLoadedState.copyWith(filteredClinics: clinics));
      } else {
        emit(PatientError('تنسيق بيانات العيادات غير صحيح'));
      }
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحميل العيادات'));
    }
  }

  Future<void> fetchDoctors(String clinicId) async {
    final currentLoadedState = _getCurrentData();
    emit(PatientLoading());
    try {
      final response = await _apiService.getDoctorsByClinic(clinicId);
      if (response is List) {
        final doctors = response.map((e) => DoctorModel.fromJson(e)).toList();
        emit(currentLoadedState.copyWith(doctors: doctors));
      } else {
        emit(PatientError('تنسيق بيانات الأطباء غير صحيح'));
      }
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحميل الأطباء'));
    }
  }


  Future<void> bookAppointment({
    required String patientId,
    required String clinicId,
    required String doctorId,
    required String date,
    required String time,
    String? notes,
  }) async {
    emit(PatientLoading());
    try {
      final response = await _apiService.createAppointment(
        patientId: patientId,
        clinicId: clinicId,
        doctorId: doctorId,
        date: date,
        time: time,
        notes: notes,
      );
      
      final appointmentId = response['id']?.toString() ?? response['data']?['id']?.toString() ?? '';
      
      // Re-fetch appointments after booking
      await fetchAppointments(patientId);
      emit(PatientBookingSuccess(appointmentId, _getCurrentData()));
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء حجز الموعد'));
    }
  }

  Future<void> fetchAppointments(String patientId, {String? status}) async {
    final current = _getCurrentData();
    emit(current.copyWith(isAppointmentsLoading: true));
    try {
      List<AppointmentModel> allAppts = [];
      
      if (status == null) {
        // Fetch common statuses in parallel to ensure all tabs in UI are populated
        final results = await Future.wait([
          _apiService.getAppointments(patientId, status: 'pending').catchError((_) => []),
          _apiService.getAppointments(patientId, status: 'confirmed').catchError((_) => []),
          _apiService.getAppointments(patientId, status: 'waiting').catchError((_) => []),
          _apiService.getAppointments(patientId, status: 'completed').catchError((_) => []),
          _apiService.getAppointments(patientId, status: 'done').catchError((_) => []),
          _apiService.getAppointments(patientId, status: 'cancelled').catchError((_) => []),
        ]);
        
        for (var res in results) {
          if (res is List) {
            allAppts.addAll(res
                .whereType<Map<String, dynamic>>()
                .map((e) => AppointmentModel.fromJson(e)));
          }
        }
        
        // De-duplicate by ID to be safe
        final seenIds = <String>{};
        allAppts = allAppts.where((a) => seenIds.add(a.id)).toList();
      } else {
        final response = await _apiService.getAppointments(patientId, status: status);
        if (response is List) {
          allAppts = response
              .whereType<Map<String, dynamic>>()
              .map((e) => AppointmentModel.fromJson(e))
              .toList();
        }
      }

      emit(_getCurrentData().copyWith(
        appointments: allAppts, 
        isAppointmentsLoading: false
      ));
    } on ApiException catch (e) {
      emit(_getCurrentData().copyWith(isAppointmentsLoading: false));
      emit(PatientActionError(e.message, _getCurrentData()));
    } catch (e) {
      emit(_getCurrentData().copyWith(isAppointmentsLoading: false));
      emit(PatientActionError('حدث خطأ أثناء تحميل المواعيد', _getCurrentData()));
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    final current = _getCurrentData();
    emit(current.copyWith(isAppointmentsLoading: true));
    try {
      await _apiService.updateAppointmentStatus(appointmentId: appointmentId, status: status);
      
      // Update local state if it's the selected one
      if (current.selectedAppointment?.id == appointmentId) {
        emit(current.copyWith(
          selectedAppointment: current.selectedAppointment!.copyWith(status: status),
          isAppointmentsLoading: false
        ));
      }
      
      // Also update in the list
      if (current.appointments != null) {
        final updatedList = current.appointments!.map((a) {
          return a.id == appointmentId ? a.copyWith(status: status) : a;
        }).toList();
        emit(_getCurrentData().copyWith(appointments: updatedList, isAppointmentsLoading: false));
      }

      // Re-fetch to be sure
      final profile = current.profile;
      if (profile != null) {
        await fetchAppointments(profile.id);
      }
      
    } on ApiException catch (e) {
      emit(current.copyWith(isAppointmentsLoading: false));
      emit(PatientActionError(e.message, _getCurrentData()));
    } catch (e) {
      emit(current.copyWith(isAppointmentsLoading: false));
      emit(PatientActionError('حدث خطأ أثناء تحديث حالة الموعد', _getCurrentData()));
    }
  }

  Future<void> fetchAppointmentDetails(String appointmentId, {bool forceRefresh = false}) async {
    final current = _getCurrentData();

    if (!forceRefresh) {
      final existing = (current.appointments ?? []).cast<AppointmentModel?>().firstWhere(
            (a) => a?.id == appointmentId,
            orElse: () => null,
          );
      if (existing != null) {
        emit(current.copyWith(selectedAppointment: existing, isApptDetailLoading: false));
        return;
      }
    }

    emit(current.copyWith(isApptDetailLoading: true, selectedAppointment: null));
    try {
      final response = await _apiService.getAppointmentDetails(appointmentId);
      if (response is Map<String, dynamic>) {
        final appt = AppointmentModel.fromJson(response);
        emit(_getCurrentData().copyWith(selectedAppointment: appt, isApptDetailLoading: false));
      } else {
        emit(_getCurrentData().copyWith(isApptDetailLoading: false));
        emit(PatientActionError('تنسيق بيانات تفاصيل الموعد غير صحيح', _getCurrentData()));
      }
    } on ApiException catch (e) {
      emit(_getCurrentData().copyWith(isApptDetailLoading: false));
      emit(PatientActionError(e.message, _getCurrentData()));
    } catch (e) {
      emit(_getCurrentData().copyWith(isApptDetailLoading: false));
      emit(PatientActionError('حدث خطأ أثناء تحميل تفاصيل الموعد', _getCurrentData()));
    }
  }

  // Future<void> cancelAppointment(String appointmentId, String patientId) async {
  //   emit(PatientLoading());
  //   try {
  //     await _apiService.cancelAppointment(appointmentId);
  //     // Re-fetch appointments after cancellation
  //     await fetchAppointments(patientId);
  //     emit(PatientActionSuccess('تم إلغاء الموعد بنجاح'));
  //   } on ApiException catch (e) {
  //     emit(PatientError(e.message));
  //   } catch (e) {
  //     emit(PatientError('حدث خطأ أثناء إلغاء الموعد'));
  //   }
  // }
  Future<void> fetchMedicalRecords(String patientId) async {
    final current = _getCurrentData();
    emit(current.copyWith(isRecordsLoading: true));
    try {
      final response = await _apiService.getPatientRecords(patientId);
      if (response is List) {
        final rawRecords = response.map((e) => MedicalRecordModel.fromJson(e)).toList();
        final records = _enrichRecords(rawRecords);
        emit(_getCurrentData().copyWith(medicalRecords: records, isRecordsLoading: false));
      } else {
        emit(_getCurrentData().copyWith(isRecordsLoading: false));
        emit(PatientActionError('تنسيق بيانات السجلات الطبية غير صحيح', _getCurrentData()));
      }
    } on ApiException catch (e) {
      emit(_getCurrentData().copyWith(isRecordsLoading: false));
      emit(PatientActionError(e.message, _getCurrentData()));
    } catch (e) {
      emit(_getCurrentData().copyWith(isRecordsLoading: false));
      emit(PatientActionError('حدث خطأ أثناء تحميل السجلات الطبية', _getCurrentData()));
    }
  }

  Future<void> fetchMedicalRecordDetails(String recordId, {bool forceRefresh = false}) async {
    final current = _getCurrentData();
    
    // 1. Try to find in already loaded records (skip if forceRefresh)
    if (!forceRefresh) {
      final records = current.medicalRecords ?? [];
      MedicalRecordModel? found;
      for (final r in records) {
        if (r.id == recordId) {
          found = r;
          break;
        }
      }

      if (found != null) {
        emit(current.copyWith(selectedRecord: found, isRecordDetailLoading: false));
        return;
      }
    }

    // 2. If not found, we might need to fetch the list (it contains all data)
    final patientId = current.profile?.id;
    if (patientId != null) {
      emit(current.copyWith(isRecordDetailLoading: true, selectedRecord: null));
      try {
        await fetchMedicalRecords(patientId);
        final freshRecords = _getCurrentData().medicalRecords ?? [];
        MedicalRecordModel? freshFound;
        for (final r in freshRecords) {
          if (r.id == recordId) {
            freshFound = r;
            break;
          }
        }
        
        if (freshFound != null) {
          emit(_getCurrentData().copyWith(selectedRecord: freshFound, isRecordDetailLoading: false));
        } else {
          emit(_getCurrentData().copyWith(isRecordDetailLoading: false));
          emit(PatientActionError('السجل غير موجود', _getCurrentData()));
        }
      } catch (e) {
        emit(_getCurrentData().copyWith(isRecordDetailLoading: false));
        emit(PatientActionError('فشل في تحميل بيانات السجلات', _getCurrentData()));
      }
    } else {
      emit(PatientActionError('لا يمكن تحميل التفاصيل: معرف المريض مفقود', current));
    }
  }

  Future<void> fetchPatientProfile(String patientId) async {
    emit(PatientLoading());
    try {
      final response = await _apiService.getPatientProfile(patientId);
      if (response is Map<String, dynamic>) {
        final profile = PatientModel.fromJson(response);
        emit(_getCurrentData().copyWith(profile: profile));
      }
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحميل الملف الشخصي'));
    }
  }
  Future<void> fetchClinicDetails(String clinicId) async {
    final currentLoadedState = _getCurrentData();
    emit(currentLoadedState.copyWith(isClinicLoading: true));
    try {
      final clinicResponse = await _apiService.getClinicDetails(clinicId);
      final doctorResponse = await _apiService.getDoctorsByClinic(clinicId);
      
      ClinicModel? clinic;
      if (clinicResponse is Map<String, dynamic>) {
        clinic = ClinicModel.fromJson(clinicResponse);
      } else if (clinicResponse is List && clinicResponse.isNotEmpty) {
        clinic = ClinicModel.fromJson(clinicResponse.first);
      }

      List<DoctorModel> doctors = [];
      if (doctorResponse is List) {
        doctors = doctorResponse.map((e) => DoctorModel.fromJson(e)).toList();
      }

      emit(currentLoadedState.copyWith(
        selectedClinic: clinic,
        doctors: doctors,
        isClinicLoading: false,
      ));
    } on ApiException catch (e) {
      emit(currentLoadedState.copyWith(isClinicLoading: false));
      emit(PatientError(e.message));
    } catch (e) {
      emit(currentLoadedState.copyWith(isClinicLoading: false));
      emit(PatientError('حدث خطأ أثناء تحميل تفاصيل العيادة'));
    }
  }

  Future<void> fetchDoctorSlots({
    required String doctorId,
    required String date,
  }) async {
    final currentLoadedState = _getCurrentData();
    emit(currentLoadedState.copyWith(isSlotsLoading: true, availableSlots: []));
    try {
      final response = await _apiService.getDoctorSlots(
        doctorId: doctorId,
        date: date,
      );
      
      List<String> slots = [];
      if (response is Map<String, dynamic> && response.containsKey('available_slots')) {
        final List available = response['available_slots'];
        slots = available.map((e) => e.toString()).toList();
      } else if (response is List) {
        slots = response.map((e) => e.toString()).toList();
      }

      emit(currentLoadedState.copyWith(
        availableSlots: slots,
        isSlotsLoading: false,
      ));
    } on ApiException catch (e) {
      emit(currentLoadedState.copyWith(isSlotsLoading: false));
      emit(PatientError(e.message));
    } catch (e) {
      emit(currentLoadedState.copyWith(isSlotsLoading: false));
      emit(PatientError('حدث خطأ أثناء تحميل مواعيد الطبيب'));
    }
  }

  Future<void> updateProfile({
    required String patientId,
    String? name,
    String? bloodType,
    String? gender,
    String? birthDate,
    String? allergies,
  }) async {
    try {
      await _apiService.updatePatientProfile(
        patientId: patientId,
        name: name,
        bloodType: bloodType,
        gender: gender,
        birthDate: birthDate,
        allergies: allergies,
      );
      // Refresh home data to get updated profile
      await fetchHomeData(patientId);
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحديث الملف الشخصي'));
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    emit(PatientInitial());
  }
}
