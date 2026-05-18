import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/patient_model.dart';
import '../../../../data/models/medical_record_model.dart';
import '../../../../data/models/clinic_model.dart';
import '../../../../data/models/clinic_home_model.dart';
import '../../../../data/models/doctor_model.dart';

import '../../../../data/models/specialty_model.dart';

part 'clinic_state.dart';

class ClinicCubit extends Cubit<ClinicState> {
  final ApiService _apiService;
  ClinicLoaded? lastLoadedData;

  ClinicCubit({ApiService? apiService})
      : _apiService = apiService ?? ApiService.instance,
        super(ClinicInitial());

  Future<void> fetchSpecialties() async {
    // Keep current data if we are in Loaded state
    final snapshot = lastLoadedData;
    try {
      final response = await _apiService.getSpecialties();
      final List<SpecialtyModel> specialties = (response as List)
          .map((e) => SpecialtyModel.fromJson(e))
          .toList();

      lastLoadedData = (snapshot ?? ClinicLoaded()).copyWith(specialties: specialties);
      emit(lastLoadedData!);
    } catch (e) {
      // Don't emit error for specialties unless critical, just keep current state
    }
  }

  ClinicLoaded _getCurrentData() {
    if (state is ClinicLoaded) {
      lastLoadedData = state as ClinicLoaded;
      return lastLoadedData!;
    }
    return lastLoadedData ?? ClinicLoaded();
  }

  Future<void> fetchClinicHome(String clinicId) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getClinicHome(clinicId);
      final homeData = ClinicHomeModel.fromJson(response);
      lastLoadedData = _getCurrentData().copyWith(homeData: homeData);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل بيانات الرئيسية', homeData: lastLoadedData?.homeData));
    }
  }

  Future<void> fetchClinicStats(String clinicId) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getClinicStats(clinicId);
      lastLoadedData = _getCurrentData().copyWith(stats: response);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل الإحصائيات', homeData: lastLoadedData?.homeData));
    }
  }

  Future<void> fetchAppointments(String clinicId, {String? status}) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getClinicAppointments(
        clinicId: clinicId,
        status: status,
      );
      final appointments = response.map((e) => AppointmentModel.fromJson(e)).toList();
      lastLoadedData = _getCurrentData().copyWith(appointments: appointments);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل المواعيد', homeData: lastLoadedData?.homeData));
    }
  }

  Future<void> fetchClinicPatients(String clinicId) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      // Fetch appointments for this clinic
      final response = await _apiService.getClinicAppointments(clinicId: clinicId);
      final List<AppointmentModel> allAppts = [];

      if (response is List) {
        allAppts.addAll(response.map((e) => AppointmentModel.fromJson(e)));
      } else if (response is Map && response['data'] is List) {
        final List data = response['data'];
        allAppts.addAll(data.map((e) => AppointmentModel.fromJson(e)));
      }

      final patientsMap = <String, PatientModel>{};

      // 1. First, populate from homeData (which has rich patient objects)
      if (lastLoadedData?.homeData?.upcomingAppointments != null) {
        for (var appt in lastLoadedData!.homeData!.upcomingAppointments!) {
          if (appt.patient != null) {
            patientsMap[appt.patient!.id] = appt.patient!;
          } else if (appt.patientId != null) {
            // Fallback to minimal patient if object missing
            patientsMap[appt.patientId!] = PatientModel(
              id: appt.patientId!,
              name: 'مريض #${appt.patientId!.substring(0, 4)}',
              phone: '',
            );
          }
        }
      }

      // 2. Then, add from allAppts (which might have minimal data)
      for (var appt in allAppts) {
        if (appt.patient != null) {
          // If we already have a rich object from homeData, don't overwrite with a potentially poorer one
          if (!patientsMap.containsKey(appt.patient!.id) || patientsMap[appt.patient!.id]!.phone.isEmpty) {
            patientsMap[appt.patient!.id] = appt.patient!;
          }
        } else if (appt.patientId != null && !patientsMap.containsKey(appt.patientId!)) {
          // If we only have an ID, create a placeholder
          patientsMap[appt.patientId!] = PatientModel(
            id: appt.patientId!,
            name: 'مريض #${appt.patientId!.substring(0, 4)}',
            phone: '',
          );
        }
      }

      final patients = patientsMap.values.toList();

      lastLoadedData = _getCurrentData().copyWith(
        patients: patients,
        appointments: allAppts,
      );
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل قائمة المرضى', homeData: lastLoadedData?.homeData));
    }
  }

  // ── POST /doctors — add new doctor ──────────────────────────
  Future<void> addDoctor({
    required String clinicId,
    required String name,
    int? specialtyId,
    String? bio,
    int? yearsExperience,
    bool isAvailable = true,
    Map<String, dynamic>? workingHours,
  }) async {
    final snapshot = lastLoadedData;
    emit(ClinicLoading(homeData: snapshot?.homeData));
    try {
      final response = await _apiService.createDoctor(
        clinicId:        clinicId,
        name:            name,
        specialtyId:     specialtyId,
        bio:             bio,
        yearsExperience: yearsExperience,
        isAvailable:     isAvailable,
        workingHours:    workingHours,
      );
      DoctorModel? newDoctor;
      if (response['data'] != null) {
        newDoctor = DoctorModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      final updatedDoctors = [
        ...?(snapshot?.doctors),
        if (newDoctor != null) newDoctor,
      ];
      lastLoadedData = (snapshot ?? ClinicLoaded()).copyWith(doctors: updatedDoctors);
      emit(lastLoadedData!);
      emit(ClinicActionSuccess('تم إضافة الطبيب بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: snapshot?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء إضافة الطبيب', homeData: snapshot?.homeData));
    }
  }

    Future<void> fetchClinicDoctors(String clinicId) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getDoctorsByClinic(clinicId);
      final doctors = (response as List).map((e) => DoctorModel.fromJson(e)).toList();

      lastLoadedData = _getCurrentData().copyWith(doctors: doctors);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل قائمة الأطباء', homeData: lastLoadedData?.homeData));
    }
  }


  Future<void> fetchPatientDetails({required String clinicId, required String patientId}) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getClinicPatientDetails(
        clinicId: clinicId,
        patientId: patientId,
      );

      PatientModel? patientDetails;
      if (response['patient'] != null) {
        patientDetails = PatientModel.fromJson(response['patient']);
      }

      final List<MedicalRecordModel> medicalRecords = [];
      if (response['medical_records'] is List) {
        medicalRecords.addAll((response['medical_records'] as List)
            .map((e) => MedicalRecordModel.fromJson(e)));
      }

      final List<AppointmentModel> appointments = [];
      if (response['appointments'] is List) {
        appointments.addAll((response['appointments'] as List)
            .map((e) => AppointmentModel.fromJson(e)));
      }

      final Map<String, dynamic> summary = response['summary'] ?? {};

      lastLoadedData = _getCurrentData().copyWith(
        patientDetails: patientDetails,
        patientMedicalRecords: medicalRecords,
        patientAppointments: appointments,
        patientSummary: summary,
      );
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل بيانات المريض',
          homeData: lastLoadedData?.homeData));
    }
  }

  Future<void> addMedicalRecord({
    required String patientId,
    required String clinicId,
    String? appointmentId,
    required String diagnosis,
    required String medicines,
    required String procedure,
    required String notes,
    required String visitType,
    required String followUp,
    required double fee,
    required String date,
  }) async {
    emit(ClinicLoading());
    try {
      await _apiService.createMedicalRecord(
        patientId: patientId,
        clinicId: clinicId,
        appointmentId: appointmentId,
        diagnosis: diagnosis,
        medicines: medicines,
        procedure: procedure,
        notes: notes,
        visitType: visitType,
        followUp: followUp,
        fee: fee,
        date: date,
      );

      // Re-fetch patient details (which includes records)
      await fetchPatientDetails(clinicId: clinicId,patientId: patientId);
      emit(ClinicActionSuccess('تم إضافة السجل الطبي بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء إضافة السجل الطبي'));
    }
  }

  Future<void> fetchAppointmentsByDate({
    required String clinicId,
    required String date,
  }) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      final response = await _apiService.getAppointmentsByDate(
        clinicId: clinicId,
        date: date,
      );
      final List<AppointmentModel> appointments = [];
      if (response is List) {
        appointments.addAll(response.map((e) => AppointmentModel.fromJson(e)));
      } else if (response is Map && response['data'] is List) {
        final List data = response['data'];
        appointments.addAll(data.map((e) => AppointmentModel.fromJson(e)));
      }

      lastLoadedData = _getCurrentData().copyWith(appointments: appointments);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل مواعيد هذا اليوم', homeData: lastLoadedData?.homeData));
    }
  }

  Future<void> fetchClinicProfile(String clinicId) async {
    emit(ClinicLoading());
    try {
      final response = await _apiService.getClinicDetails(clinicId);
      final profile = ClinicModel.fromJson(response);
      lastLoadedData = _getCurrentData().copyWith(profile: profile);
      emit(lastLoadedData!);
    } on ApiException catch (e) {
      emit(ClinicError(e.message));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحميل الملف الشخصي للعيادة'));
    }
  }

  Future<void> updateClinicProfile({
    required String clinicId,
    String? name,
    String? phone,
    String? email,
    String? specialty,
    String? location,
    double? price,
    String? workingHours,
    String? about,
  }) async {
    final snapshot = lastLoadedData;
    emit(ClinicLoading(homeData: snapshot?.homeData));
    try {
      final response = await _apiService.updateClinicProfile(
        clinicId: clinicId,
        name: name,
        phone: phone,
        email: email,
        specialty: specialty,
        location: location,
        price: price,
        workingHours: workingHours,
        about: about,
      );

      // Update profile directly from API response — no second fetch needed
      ClinicModel? updatedProfile = snapshot?.profile;
      if (response['data'] != null) {
        updatedProfile = ClinicModel.fromJson(response['data'] as Map<String, dynamic>);
      } else if (response['id'] != null) {
        updatedProfile = ClinicModel.fromJson(response);
      }

      lastLoadedData = (snapshot ?? ClinicLoaded()).copyWith(profile: updatedProfile);
      emit(lastLoadedData!);
      emit(ClinicActionSuccess('تم تحديث بيانات العيادة بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: snapshot?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحديث بيانات العيادة', homeData: snapshot?.homeData));
    }
  }

  Future<void> updateDoctorSchedule({
    required String doctorId,
    required Map<String, dynamic> workingHours,
    List<String>? offDays,
    int? appointmentDuration,
  }) async {
    // Snapshot BEFORE emitting loading so we can restore all data on success
    final snapshot = lastLoadedData;
    emit(ClinicLoading(homeData: snapshot?.homeData));
    try {
      final response = await _apiService.updateDoctorSchedule(
        doctorId: doctorId,
        workingHours: workingHours,
        offDays: offDays,
        appointmentDuration: appointmentDuration,
      );

      // Update only the affected doctor in the local list from the API response
      // Avoids a nested fetchClinicDoctors() which causes a second ClinicLoading
      // that wipes lastLoadedData before ClinicActionSuccess fires
      List<DoctorModel>? updatedDoctors = snapshot?.doctors;
      if (response['data'] != null) {
        final updatedDoctor = DoctorModel.fromJson(response['data'] as Map<String, dynamic>);
        updatedDoctors = (snapshot?.doctors ?? []).map((d) {
          return d.id == doctorId ? updatedDoctor : d;
        }).toList();
      }

      // Restore full state with updated doctors list
      lastLoadedData = (snapshot ?? ClinicLoaded()).copyWith(doctors: updatedDoctors);

      // Emit ClinicLoaded FIRST so every screen behind this one already has data
      // then emit success so BlocListener can show snackbar and pop
      emit(lastLoadedData!);
      emit(ClinicActionSuccess('تم تحديث جدول الطبيب بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: snapshot?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحديث جدول الطبيب', homeData: snapshot?.homeData));
    }
  }

  Future<void> changeClinicPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // Snapshot before loading so we can restore on success/error
    final snapshot = lastLoadedData;
    emit(ClinicLoading(homeData: snapshot?.homeData));
    try {
      await _apiService.changeClinicPassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      // Restore full data so screens behind aren't null
      if (snapshot != null) emit(snapshot);
      emit(ClinicActionSuccess('تم تغيير كلمة المرور بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: snapshot?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تغيير كلمة المرور', homeData: snapshot?.homeData));
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    emit(ClinicLoading(homeData: lastLoadedData?.homeData));
    try {
      await _apiService.updateAppointmentStatus(appointmentId: appointmentId, status: status);

      // Update local state
      if (lastLoadedData?.appointments != null) {
        final updatedList = lastLoadedData!.appointments!.map((a) {
          return a.id == appointmentId ? a.copyWith(status: status) : a;
        }).toList();
        lastLoadedData = lastLoadedData!.copyWith(appointments: updatedList);
      }

      // If it's the selected appointment in details, update it too
      if (lastLoadedData?.patientAppointments != null) {
        final updatedList = lastLoadedData!.patientAppointments!.map((a) {
          return a.id == appointmentId ? a.copyWith(status: status) : a;
        }).toList();
        lastLoadedData = lastLoadedData!.copyWith(patientAppointments: updatedList);
      }

      emit(lastLoadedData!);
      emit(ClinicActionSuccess('تم تحديث حالة الموعد بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message, homeData: lastLoadedData?.homeData));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحديث حالة الموعد', homeData: lastLoadedData?.homeData));
    }
  }
}
