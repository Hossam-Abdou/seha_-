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
          print('ApiService: Requesting ${options.path} with token: ${token?.substring(0, 10)}...');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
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
      throw ApiException(message: 'حدث خطأ غير متوقع: $e');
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
    String code = "965",
  }) async {
    final response = await _processRequest(() => _dio.post(
      ApiConstants.registerPatient,
      data: {
        'code': code,
        'phone': phone,
        'password': password,
        'name': name,
        'email': email,
        'birth_date': birthDate,
        'gender': gender,
        'blood_type': bloodType,
      },
    ));

    if (response['user_id'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', response['user_id']);
      await prefs.setString('role', 'patient');
    }

    return response;
  }

  Future<Map<String, dynamic>> loginPatient({
    required String phone,
    required String password,
    String code = "965",
  }) async {
    final response = await _processRequest(() => _dio.post(
      ApiConstants.loginPatient,
      data: {
        'code': code,
        'phone': phone,
        'password': password,
      },
    ));

    // Store token automatically upon successful login
    final prefs = await SharedPreferences.getInstance();
    final token = response['access_token'] ?? response['token'];
    if (token != null) {
      await prefs.setString('access_token', token);
    }
    if (response['user_id'] != null) {
      await prefs.setString('user_id', response['user_id']);
    }
    await prefs.setString('role', response['role'] ?? 'patient');

    return response;
  }

  Future<dynamic> getSpecialties() async {
    final response = await _processRequest(() => _dio.get(ApiConstants.specialties));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getClinics({String? specialty, String? search, String? specialtyId}) async {
    final Map<String, dynamic> queryParameters = {};
    if (specialty != null && specialty.isNotEmpty) {
      queryParameters['specialty'] = specialty;
    }
    if (specialtyId != null && specialtyId.isNotEmpty) {
      queryParameters['specialty_id'] = specialtyId;
    }
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final response = await _processRequest(() => _dio.get(
      ApiConstants.clinics,
      queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getClinicDetails(String clinicId) async {
    final response = await _processRequest(() => _dio.get('${ApiConstants.clinics}/$clinicId'));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  // ── POST /doctors ───────────────────────────────────────────
  Future<Map<String, dynamic>> createDoctor({
    required String clinicId,
    required String name,
    int? specialtyId,
    String? bio,
    int? yearsExperience,
    bool isAvailable = true,
    Map<String, dynamic>? workingHours,
  }) async {
    return await _processRequest(() => _dio.post(
      ApiConstants.doctors,
      data: {
        'clinic_id':   clinicId,
        'name':        name,
        if (specialtyId != null)     'specialty_id':    specialtyId,
        if (bio != null)             'bio':             bio,
        if (yearsExperience != null) 'years_experience': yearsExperience,
        'is_available': isAvailable,
        if (workingHours != null)    'working_hours':   workingHours,
      },
    ));
  }

  Future<dynamic> getDoctorsByClinic(String clinicId) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.doctors,
      queryParameters: {'clinic_id': clinicId},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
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



  Future<dynamic> getAppointments(String patientId, {String? status}) async {
    final Map<String, dynamic> queryParameters = {'patient_id': patientId};
    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final response = await _processRequest(() => _dio.get(
      ApiConstants.appointments,
      queryParameters: queryParameters,
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> cancelAppointment(String appointmentId) async {
    final response = await _processRequest(() => _dio.put(
      '${ApiConstants.appointments}/$appointmentId',
      data: {'status': 'cancelled'},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getPatientProfile(String patientId) async {
    final response = await _processRequest(() => _dio.get('${ApiConstants.patients}/$patientId'));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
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
      '${ApiConstants.patients}/$patientId',
      data: data,
    ));
  }

  Future<dynamic> getPatientMedicalRecords(String patientId) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.medicalRecords,
      queryParameters: {'patient_id': patientId},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getMedicalRecordDetails(String recordId) async {
    final response = await _processRequest(() => _dio.get('${ApiConstants.medicalRecords}/$recordId'));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  // ==========================================
  // CLINIC ENDPOINTS
  // ==========================================

  Future<Map<String, dynamic>> registerClinic({
    required String phone,
    required String password,
    required String name,
    String code = "965",
    int? specialtyId,
    String? email,
    String? location,
    String? area,
    String? addressDetails,
    double? price,
    String? about,
  }) async {
    final response = await _processRequest(() => _dio.post(
      ApiConstants.registerClinic,
      data: {
        'code': code,
        'phone': phone,
        'password': password,
        'name': name,
        if (specialtyId != null)    'specialty_id':    specialtyId,
        if (email != null)          'email':           email,
        if (location != null)       'location':        location,
        if (area != null)           'area':            area,
        if (addressDetails != null) 'address_details': addressDetails,
        if (price != null)          'price':           price,
        if (about != null)          'about':           about,
      },
    ));

    if (response['user_id'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', response['user_id']);
      await prefs.setString('role', 'clinic');
    }

    return response;
  }

  Future<Map<String, dynamic>> loginClinic({
    required String phone,
    required String password,
    String code = "965",
  }) async {
    final response = await _processRequest(() => _dio.post(
      ApiConstants.loginClinic,
      data: {
        'code': code,
        'phone': phone,
        'password': password,
      },
    ));

    // Store token automatically upon successful login
    final prefs = await SharedPreferences.getInstance();
    final token = response['access_token'] ?? response['token'];
    if (token != null) {
      await prefs.setString('access_token', token);
    }
    if (response['user_id'] != null) {
      await prefs.setString('user_id', response['user_id']);
    }
    await prefs.setString('role', response['role'] ?? 'clinic');

    return response;
  }

  Future<Map<String, dynamic>> getClinicStats(String clinicId) async {
    return await _processRequest(() => _dio.get(
      ApiConstants.clinicStats,
      queryParameters: {'clinic_id': clinicId},
    ));
  }

  Future<Map<String, dynamic>> getClinicHome(String clinicId) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.clinicHome,
      queryParameters: {'clinic_id': clinicId},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getClinicPatientDetails({required String clinicId, required String patientId}) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.clinicPatient,
      queryParameters: {
        'clinic_id': clinicId,
        'patient_id': patientId,
      },
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getClinicAppointments({
    required String clinicId,
    String? status,
  }) async {
    final Map<String, dynamic> queryParameters = {'clinic_id': clinicId};
    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final response = await _processRequest(() => _dio.get(
      ApiConstants.appointments,
      queryParameters: queryParameters,
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> updateAppointmentStatus({
    required String appointmentId,
    required String status, // 'confirmed' | 'completed' | 'cancelled'
  }) async {
    final response = await _processRequest(() => _dio.put(
      '${ApiConstants.appointments}/$appointmentId',
      data: {'status': status},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<Map<String, dynamic>> createMedicalRecord({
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
    return await _processRequest(() => _dio.post(
      ApiConstants.medicalRecords,
      data: {
        'patient_id': patientId,
        'clinic_id': clinicId,
        if (appointmentId != null) 'appointment_id': appointmentId,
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
    String? phone,
    String? email,
    String? specialty,
    String? location,
    double? price,
    String? workingHours,
    String? about,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (email != null) data['email'] = email;
    if (specialty != null) data['specialty'] = specialty;
    if (location != null) data['location'] = location;
    if (price != null) data['price'] = price;
    if (workingHours != null) data['working_hours'] = workingHours;
    if (about != null) data['about'] = about;

    return await _processRequest(() => _dio.put(
      '${ApiConstants.clinics}/$clinicId',
      data: data,
    ));
  }

  Future<dynamic> getDoctorSlots({
    required String doctorId,
    required String date,
  }) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.slots,
      queryParameters: {
        'doctor_id': doctorId,
        'date': date,
      },
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getAppointmentsByDate({
    required String clinicId,
    required String date,
  }) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.appointmentsByDate,
      queryParameters: {
        'clinic_id': clinicId,
        'date': date,
      },
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getPatientHome(String patientId) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.patientHome,
      queryParameters: {
        'patient_id': patientId,
        'upcoming': true,
      },
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getPatientRecords(String patientId) async {
    final response = await _processRequest(() => _dio.get(
      ApiConstants.medicalRecords,
      queryParameters: {'patient_id': patientId},
    ));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  Future<dynamic> getPatientRecordDetails(String recordId) async {
    final response = await _processRequest(() => _dio.get('${ApiConstants.medicalRecords}/$recordId'));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }



  Future<dynamic> getAppointmentDetails(String appointmentId) async {
    final response = await _processRequest(() => _dio.get('${ApiConstants.appointments}/$appointmentId'));
    if (response is Map && response.containsKey('data')) return response['data'];
    return response;
  }

  // ── UPDATE DOCTOR SCHEDULE ─────────────────────────────
  // PUT /doctors/:id/schedule — partial update supported
  Future<Map<String, dynamic>> updateDoctorSchedule({
    required String doctorId,
    required Map<String, dynamic> workingHours,
    List<String>? offDays,
    int? appointmentDuration,
  }) async {
    final Map<String, dynamic> data = {'working_hours': workingHours};
    if (offDays != null) data['off_days'] = offDays;
    if (appointmentDuration != null) data['appointment_duration'] = appointmentDuration;
    return await _processRequest(() => _dio.put(
      '${ApiConstants.doctors}/$doctorId/schedule',
      data: data,
    ));
  }

  // ── CHANGE CLINIC PASSWORD ───────────────────────────────
  // POST /auth/change-password/clinic
  Future<Map<String, dynamic>> changeClinicPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return await _processRequest(() => _dio.post(
      ApiConstants.changePasswordClinic,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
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
