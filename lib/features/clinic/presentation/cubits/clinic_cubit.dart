import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/patient_model.dart';
import '../../../../data/models/medical_record_model.dart';
import '../../../../data/models/clinic_model.dart';
import '../../../../data/models/clinic_home_model.dart';
import '../../../../data/models/doctor_model.dart';

part 'clinic_state.dart';

class ClinicCubit extends Cubit<ClinicState> {
  final ApiService _apiService;
  ClinicLoaded? lastLoadedData;

  ClinicCubit({ApiService? apiService}) 
      : _apiService = apiService ?? ApiService.instance, 
        super(ClinicInitial());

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
    String? specialty,
    String? location,
    double? price,
    String? workingHours,
    String? about,
  }) async {
    emit(ClinicLoading());
    try {
      await _apiService.updateClinicProfile(
        clinicId: clinicId,
        name: name,
        specialty: specialty,
        location: location,
        price: price,
        workingHours: workingHours,
        about: about,
      );
      
      // Re-fetch profile
      await fetchClinicProfile(clinicId);
      emit(ClinicActionSuccess('تم تحديث بيانات العيادة بنجاح'));
    } on ApiException catch (e) {
      emit(ClinicError(e.message));
    } catch (e) {
      emit(ClinicError('حدث خطأ أثناء تحديث بيانات العيادة'));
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
