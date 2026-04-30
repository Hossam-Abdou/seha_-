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

  Future<void> fetchHomeData(String patientId) async {
    emit(PatientLoading());
    print('PatientCubit: Starting fetchHomeData for $patientId');

    PatientModel? profile;
    List<SpecialtyModel> specialties = [];
    List<ClinicModel> clinics = [];
    List<AppointmentModel> appointments = [];
    
    String errorLog = "";

    // 1. Fetch Profile
    try {
      final dynamic response = await _apiService.getPatientProfile(patientId);
      print('PatientCubit: Profile response: $response');
      if (response is Map<String, dynamic>) {
        profile = PatientModel.fromJson(response);
      } else if (response is List && response.isNotEmpty) {
        profile = PatientModel.fromJson(response.first);
      } else {
        errorLog += "Profile: Unexpected format or empty | ";
      }
    } catch (e) {
      print('PatientCubit: Profile Error: $e');
      errorLog += "Profile Error: $e | ";
    }

    // 2. Fetch Specialties
    try {
      final response = await _apiService.getSpecialties();
      print('PatientCubit: Specialties count: ${response is List ? response.length : 'N/A'}');
      if (response is List) {
        specialties = response.map((e) => SpecialtyModel.fromJson(e)).toList();
      }
    } catch (e) {
      print('PatientCubit: Specialties Error: $e');
      errorLog += "Specialties Error: $e | ";
    }

    // 3. Fetch Clinics
    try {
      final response = await _apiService.getClinics();
      print('PatientCubit: Clinics count: ${response is List ? response.length : 'N/A'}');
      if (response is List) {
        clinics = response.map((e) => ClinicModel.fromJson(e)).toList();
      }
    } catch (e) {
      print('PatientCubit: Clinics Error: $e');
      errorLog += "Clinics Error: $e | ";
    }

    // 4. Fetch Appointments
    try {
      final response = await _apiService.getPatientAppointments(patientId: patientId);
      print('PatientCubit: Appointments count: ${response is List ? response.length : 'N/A'}');
      if (response is List) {
        appointments = response.map((e) => AppointmentModel.fromJson(e)).toList();
      }
    } catch (e) {
      print('PatientCubit: Appointments Error: $e');
      errorLog += "Appointments Error: $e | ";
    }

    if (profile == null && specialties.isEmpty && clinics.isEmpty && appointments.isEmpty) {
      emit(PatientError("فشل في تحميل أي بيانات. الأخطاء: $errorLog"));
    } else {
      emit(PatientLoaded(
        profile: profile,
        specialties: specialties,
        clinics: clinics,
        appointments: appointments,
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

  Future<void> fetchAppointments(String patientId, {String? status}) async {
    final currentLoadedState = _getCurrentData();
    emit(PatientLoading());
    try {
      final response = await _apiService.getPatientAppointments(
        patientId: patientId,
        status: status,
      );
      if (response is List) {
        final appointments = response.map((e) => AppointmentModel.fromJson(e)).toList();
        emit(currentLoadedState.copyWith(appointments: appointments));
      } else {
        emit(PatientError('تنسيق بيانات المواعيد غير صحيح'));
      }
    } on ApiException catch (e) {
      emit(PatientError(e.message));
    } catch (e) {
      emit(PatientError('حدث خطأ أثناء تحميل المواعيد'));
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
  //
  // Future<void> fetchMedicalRecords(String patientId) async {
  //   emit(PatientLoading());
  //   try {
  //     final response = await _apiService.getPatientMedicalRecords(patientId);
  //     final records = response.map((e) => MedicalRecordModel.fromJson(e)).toList();
  //     emit(_getCurrentData().copyWith(medicalRecords: records));
  //   } on ApiException catch (e) {
  //     emit(PatientError(e.message));
  //   } catch (e) {
  //     emit(PatientError('حدث خطأ أثناء تحميل السجلات الطبية'));
  //   }
  // }
  //
  // Future<void> fetchPatientProfile(String patientId) async {
  //   emit(PatientLoading());
  //   try {
  //     final response = await _apiService.getPatientProfile(patientId);
  //     final profile = PatientModel.fromJson(response);
  //     emit(_getCurrentData().copyWith(profile: profile));
  //   } on ApiException catch (e) {
  //     emit(PatientError(e.message));
  //   } catch (e) {
  //     emit(PatientError('حدث خطأ أثناء تحميل الملف الشخصي'));
  //   }
  // }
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
