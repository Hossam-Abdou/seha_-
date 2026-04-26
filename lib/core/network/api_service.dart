import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_constants.dart';
import 'api_exceptions.dart';

class ApiService {
  late final Dio _dio;

  ApiService._privateConstructor() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'apikey': ApiConstants.apiKey,
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer \$token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          final customException = ApiException.fromDioException(e);
          // We can't change the exception type here easily without rejecting it, 
          // so we wrap it in a throw or let the caller catch the DioException and convert it.
          // Better approach is to let it pass and catch it in the service methods, 
          // but we can also reject with a custom error if we implement a custom interceptor.
          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              error: customException,
              response: e.response,
              type: e.type,
              message: customException.message,
            ),
          );
        },
      ),
    );
  }

  static final ApiService instance = ApiService._privateConstructor();

  // Helper method to process responses and catch errors
  Future<dynamic> _processRequest(Future<Response> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiException(message: 'حدث خطأ غير متوقع: \$e');
    }
  }

  // ==========================================
  // PATIENT ENDPOINTS
  // ==========================================

  Future<Map<String, dynamic>> registerPatient({
    required String phone,
    required String password,
    required String name,
    required String email,
    required String birthDate,
    required String gender,
    required String bloodType,
  }) async {
    return await _processRequest(() => _dio.post(
          ApiConstants.registerPatient,
          data: {
            'phone': phone,
            'password': password,
            'name': name,
            'email': email,
            'birth_date': birthDate,
            'gender': gender,
            'blood_type': bloodType,
          },
        ));
  }

  Future<Map<String, dynamic>> loginPatient({
    required String phone,
    required String password,
  }) async {
    final response = await _processRequest(() => _dio.post(
          ApiConstants.loginPatient,
          data: {
            'phone': phone,
            'password': password,
          },
        ));

    // Store token automatically upon successful login
    if (response['access_token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', response['access_token']);
      await prefs.setString('user_id', response['user_id'] ?? '');
      await prefs.setString('role', response['role'] ?? 'patient');
    }

    return response; 
  }

  Future<List<dynamic>> getSpecialties() async {
    return await _processRequest(() => _dio.get(ApiConstants.specialties));
  }

  Future<List<dynamic>> getClinics({String? specialty, String? search}) async {
    final Map<String, dynamic> queryParameters = {};
    if (specialty != null && specialty.isNotEmpty) {
      queryParameters['specialty'] = specialty;
    }
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    return await _processRequest(() => _dio.get(
          ApiConstants.clinics,
          queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
        ));
  }

  Future<Map<String, dynamic>> getClinicDetails(String clinicId) async {
    return await _processRequest(() => _dio.get('\${ApiConstants.clinics}/\$clinicId'));
  }

  Future<List<dynamic>> getDoctorsByClinic(String clinicId) async {
    return await _processRequest(() => _dio.get(
          ApiConstants.doctors,
          queryParameters: {'clinic_id': clinicId},
        ));
  }

  Future<List<dynamic>> getPatientAppointments({
    required String patientId,
    String? status,
  }) async {
    final Map<String, dynamic> queryParameters = {'patient_id': patientId};
    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    return await _processRequest(() => _dio.get(
          ApiConstants.appointments,
          queryParameters: queryParameters,
        ));
  }

  Future<Map<String, dynamic>> createAppointment({
    required String patientId,
    required String clinicId,
    required String doctorId,
    required String date,
    required String time,
    String? notes,
  }) async {
    return await _processRequest(() => _dio.post(
          ApiConstants.appointments,
          data: {
            'patient_id': patientId,
            'clinic_id': clinicId,
            'doctor_id': doctorId,
            'date': date,
            'time': time,
            if (notes != null) 'notes': notes,
          },
        ));
  }

  Future<Map<String, dynamic>> getAppointmentDetails(String appointmentId) async {
    return await _processRequest(() => _dio.get('\${ApiConstants.appointments}/\$appointmentId'));
  }

  Future<Map<String, dynamic>> cancelAppointment(String appointmentId) async {
    return await _processRequest(() => _dio.put(
          '\${ApiConstants.appointments}/\$appointmentId',
          data: {'status': 'cancelled'},
        ));
  }

  Future<Map<String, dynamic>> getPatientProfile(String patientId) async {
    return await _processRequest(() => _dio.get('\${ApiConstants.patients}/\$patientId'));
  }

  Future<Map<String, dynamic>> updatePatientProfile({
    required String patientId,
    String? name,
    String? bloodType,
    String? gender,
    String? birthDate,
    String? allergies,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (bloodType != null) data['blood_type'] = bloodType;
    if (gender != null) data['gender'] = gender;
    if (birthDate != null) data['birth_date'] = birthDate;
    if (allergies != null) data['allergies'] = allergies;

    return await _processRequest(() => _dio.put(
          '\${ApiConstants.patients}/\$patientId',
          data: data,
        ));
  }

  Future<List<dynamic>> getPatientMedicalRecords(String patientId) async {
    return await _processRequest(() => _dio.get(
          ApiConstants.medicalRecords,
          queryParameters: {'patient_id': patientId},
        ));
  }

  Future<Map<String, dynamic>> getMedicalRecordDetails(String recordId) async {
    return await _processRequest(() => _dio.get('\${ApiConstants.medicalRecords}/\$recordId'));
  }

  // ==========================================
  // CLINIC ENDPOINTS
  // ==========================================

  Future<Map<String, dynamic>> registerClinic({
    required String phone,
    required String password,
    required String name,
  }) async {
    return await _processRequest(() => _dio.post(
          ApiConstants.registerClinic,
          data: {
            'phone': phone,
            'password': password,
            'name': name,
          },
        ));
  }

  Future<Map<String, dynamic>> loginClinic({
    required String phone,
    required String password,
  }) async {
    final response = await _processRequest(() => _dio.post(
          ApiConstants.loginClinic,
          data: {
            'phone': phone,
            'password': password,
          },
        ));

    // Store token automatically upon successful login
    if (response['access_token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', response['access_token']);
      await prefs.setString('user_id', response['user_id'] ?? '');
      await prefs.setString('role', response['role'] ?? 'clinic');
    }

    return response;
  }

  Future<Map<String, dynamic>> getClinicStats(String clinicId) async {
    return await _processRequest(() => _dio.get(
          ApiConstants.clinicStats,
          queryParameters: {'clinic_id': clinicId},
        ));
  }

  Future<List<dynamic>> getClinicAppointments({
    required String clinicId,
    String? status,
  }) async {
    final Map<String, dynamic> queryParameters = {'clinic_id': clinicId};
    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    return await _processRequest(() => _dio.get(
          ApiConstants.appointments,
          queryParameters: queryParameters,
        ));
  }

  Future<Map<String, dynamic>> updateAppointmentStatus({
    required String appointmentId,
    required String status, // 'confirmed' | 'completed' | 'cancelled'
  }) async {
    return await _processRequest(() => _dio.put(
          '\${ApiConstants.appointments}/\$appointmentId',
          data: {'status': status},
        ));
  }

  Future<Map<String, dynamic>> createMedicalRecord({
    required String patientId,
    required String clinicId,
    required String diagnosis,
    required String medicines,
    required String procedure,
    required String notes,
    required String visitType,
    required String followUp,
    required double fee,
    required String date,
  }) async {
    return await _processRequest(() => _dio.post(
          ApiConstants.medicalRecords,
          data: {
            'patient_id': patientId,
            'clinic_id': clinicId,
            'diagnosis': diagnosis,
            'medicines': medicines,
            'procedure': procedure,
            'notes': notes,
            'visit_type': visitType,
            'follow_up': followUp,
            'fee': fee,
            'date': date,
          },
        ));
  }

  Future<Map<String, dynamic>> updateClinicProfile({
    required String clinicId,
    String? name,
    String? specialty,
    String? location,
    double? price,
    String? workingHours,
    String? about,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (specialty != null) data['specialty'] = specialty;
    if (location != null) data['location'] = location;
    if (price != null) data['price'] = price;
    if (workingHours != null) data['working_hours'] = workingHours;
    if (about != null) data['about'] = about;

    return await _processRequest(() => _dio.put(
          '\${ApiConstants.clinics}/\$clinicId',
          data: data,
        ));
  }

  // Logout method helper
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_id');
    await prefs.remove('role');
  }
}
