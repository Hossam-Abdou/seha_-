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
          // print('ApiService: Requesting ${options.path} with token: ${token?.substring(0, 10)}...');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) => handler.next(response),
        onError: (DioException e, handler) {
          final customException = ApiException.fromDioException(e);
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

  Future<dynamic> _processRequest(Future<Response> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      if (e.error is ApiException) throw e.error as ApiException;
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiException(message: 'حدث خطأ غير متوقع: $e');
    }
  }

  // ── Save all login data including phone+code ──────────────
  // phone + code are needed by NotificationService to sign into
  // the Supabase client directly (since the Edge Function does not
  // return a refresh_token, setSession() doesn't work).
  Future<void> _saveLoginPrefs(
      Map<String, dynamic> response, {
        required String phone,
        required String code,
        required String defaultRole,
      }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = response['access_token'] ?? response['token'];
    if (token != null) await prefs.setString('access_token', token.toString());
    if (response['user_id'] != null) await prefs.setString('user_id', response['user_id'].toString());
    await prefs.setString('role',  response['role']?.toString() ?? defaultRole);
    // These two are NEW — needed by NotificationService.signIntoSupabase()
    await prefs.setString('phone', phone);
    await prefs.setString('code',  code);
  }

  // ══════════════════════════════════════════════════════════
  // PATIENT
  // ══════════════════════════════════════════════════════════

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
        'code': code, 'phone': phone, 'password': password,
        'name': name, 'email': email, 'birth_date': birthDate,
        'gender': gender, 'blood_type': bloodType,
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
      data: {'code': code, 'phone': phone, 'password': password},
    ));
    await _saveLoginPrefs(response, phone: phone, code: code, defaultRole: 'patient');
    return response;
  }

  // ══════════════════════════════════════════════════════════
  // CLINIC
  // ══════════════════════════════════════════════════════════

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
        'code': code, 'phone': phone, 'password': password, 'name': name,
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
      data: {'code': code, 'phone': phone, 'password': password},
    ));
    await _saveLoginPrefs(response, phone: phone, code: code, defaultRole: 'clinic');
    return response;
  }

  // ══════════════════════════════════════════════════════════
  // ALL OTHER ENDPOINTS — unchanged from original
  // ══════════════════════════════════════════════════════════

  Future<dynamic> getSpecialties() async {
    final r = await _processRequest(() => _dio.get(ApiConstants.specialties));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getClinics({String? specialty, String? search, String? specialtyId}) async {
    final Map<String, dynamic> q = {};
    if (specialty != null && specialty.isNotEmpty)     q['specialty']    = specialty;
    if (specialtyId != null && specialtyId.isNotEmpty) q['specialty_id'] = specialtyId;
    if (search != null && search.isNotEmpty)           q['search']       = search;
    final r = await _processRequest(() => _dio.get(ApiConstants.clinics, queryParameters: q.isNotEmpty ? q : null));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getClinicDetails(String clinicId) async {
    final r = await _processRequest(() => _dio.get('${ApiConstants.clinics}/$clinicId'));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> createDoctor({
    required String clinicId,
    required String name,
    int? specialtyId,
    String? bio,
    int? yearsExperience,
    bool isAvailable = true,
    Map<String, dynamic>? workingHours,
  }) async {
    return await _processRequest(() => _dio.post(ApiConstants.doctors, data: {
      'clinic_id': clinicId, 'name': name,
      if (specialtyId != null)     'specialty_id':     specialtyId,
      if (bio != null)             'bio':              bio,
      if (yearsExperience != null) 'years_experience': yearsExperience,
      'is_available': isAvailable,
      if (workingHours != null)    'working_hours':    workingHours,
    }));
  }

  Future<dynamic> getDoctorsByClinic(String clinicId) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.doctors, queryParameters: {'clinic_id': clinicId}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> createAppointment({
    required String patientId,
    required String clinicId,
    required String doctorId,
    required String date,
    required String time,
    String? notes,
  }) async {
    return await _processRequest(() => _dio.post(ApiConstants.appointments, data: {
      'patient_id': patientId, 'clinic_id': clinicId, 'doctor_id': doctorId,
      'date': date, 'time': time,
      if (notes != null) 'notes': notes,
    }));
  }

  Future<dynamic> getAppointments(String patientId, {String? status}) async {
    final Map<String, dynamic> q = {'patient_id': patientId};
    if (status != null && status.isNotEmpty) q['status'] = status;
    final r = await _processRequest(() => _dio.get(ApiConstants.appointments, queryParameters: q));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> cancelAppointment(String appointmentId) async {
    final r = await _processRequest(() => _dio.put(
      '${ApiConstants.appointments}/$appointmentId',
      data: {'status': 'cancelled'},
    ));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getPatientProfile(String patientId) async {
    final r = await _processRequest(() => _dio.get('${ApiConstants.patients}/$patientId'));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> updatePatientProfile({
    required String patientId,
    String? name, String? bloodType, String? gender, String? birthDate, String? allergies,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null)      data['name']       = name;
    if (bloodType != null) data['blood_type'] = bloodType;
    if (gender != null)    data['gender']     = gender;
    if (birthDate != null) data['birth_date'] = birthDate;
    if (allergies != null) data['allergies']  = allergies;
    return await _processRequest(() => _dio.put('${ApiConstants.patients}/$patientId', data: data));
  }

  Future<dynamic> getPatientMedicalRecords(String patientId) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.medicalRecords, queryParameters: {'patient_id': patientId}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getMedicalRecordDetails(String recordId) async {
    final r = await _processRequest(() => _dio.get('${ApiConstants.medicalRecords}/$recordId'));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> getClinicStats(String clinicId) async {
    return await _processRequest(() => _dio.get(ApiConstants.clinicStats, queryParameters: {'clinic_id': clinicId}));
  }

  Future<Map<String, dynamic>> getClinicHome(String clinicId) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.clinicHome, queryParameters: {'clinic_id': clinicId}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getClinicPatientDetails({required String clinicId, required String patientId}) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.clinicPatient, queryParameters: {'clinic_id': clinicId, 'patient_id': patientId}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getClinicAppointments({required String clinicId, String? status}) async {
    final Map<String, dynamic> q = {'clinic_id': clinicId};
    if (status != null && status.isNotEmpty) q['status'] = status;
    final r = await _processRequest(() => _dio.get(ApiConstants.appointments, queryParameters: q));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> updateAppointmentStatus({required String appointmentId, required String status}) async {
    final r = await _processRequest(() => _dio.put(
      '${ApiConstants.appointments}/$appointmentId',
      data: {'status': status},
    ));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> createMedicalRecord({
    required String patientId, required String clinicId, String? appointmentId,
    required String diagnosis, required String medicines, required String procedure,
    required String notes, required String visitType, required String followUp,
    required double fee, required String date,
  }) async {
    return await _processRequest(() => _dio.post(ApiConstants.medicalRecords, data: {
      'patient_id': patientId, 'clinic_id': clinicId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      'diagnosis': diagnosis, 'medicines': medicines, 'procedure': procedure,
      'notes': notes, 'visit_type': visitType, 'follow_up': followUp,
      'fee': fee, 'date': date,
    }));
  }

  Future<Map<String, dynamic>> updateClinicProfile({
    required String clinicId,
    String? name, String? phone, String? email, String? specialty,
    String? location, double? price, String? workingHours, String? about,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null)         data['name']          = name;
    if (phone != null)        data['phone']         = phone;
    if (email != null)        data['email']         = email;
    if (specialty != null)    data['specialty']     = specialty;
    if (location != null)     data['location']      = location;
    if (price != null)        data['price']         = price;
    if (workingHours != null) data['working_hours'] = workingHours;
    if (about != null)        data['about']         = about;
    return await _processRequest(() => _dio.put('${ApiConstants.clinics}/$clinicId', data: data));
  }

  Future<dynamic> getDoctorSlots({required String doctorId, required String date}) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.slots, queryParameters: {'doctor_id': doctorId, 'date': date}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getAppointmentsByDate({required String clinicId, required String date}) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.appointmentsByDate, queryParameters: {'clinic_id': clinicId, 'date': date}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getPatientHome(String patientId) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.patientHome, queryParameters: {'patient_id': patientId, 'upcoming': true}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getPatientRecords(String patientId) async {
    final r = await _processRequest(() => _dio.get(ApiConstants.medicalRecords, queryParameters: {'patient_id': patientId}));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getPatientRecordDetails(String recordId) async {
    final r = await _processRequest(() => _dio.get('${ApiConstants.medicalRecords}/$recordId'));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<dynamic> getAppointmentDetails(String appointmentId) async {
    final r = await _processRequest(() => _dio.get('${ApiConstants.appointments}/$appointmentId'));
    if (r is Map && r.containsKey('data')) return r['data'];
    return r;
  }

  Future<Map<String, dynamic>> updateDoctorSchedule({
    required String doctorId,
    required Map<String, dynamic> workingHours,
    List<String>? offDays,
    int? appointmentDuration,
  }) async {
    final Map<String, dynamic> data = {'working_hours': workingHours};
    if (offDays != null)             data['off_days']             = offDays;
    if (appointmentDuration != null) data['appointment_duration'] = appointmentDuration;
    return await _processRequest(() => _dio.put('${ApiConstants.doctors}/$doctorId/schedule', data: data));
  }

  Future<Map<String, dynamic>> changeClinicPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return await _processRequest(() => _dio.post(ApiConstants.changePasswordClinic, data: {
      'current_password': currentPassword,
      'new_password':     newPassword,
    }));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_id');
    await prefs.remove('role');
    await prefs.remove('phone');  // ← NEW
    await prefs.remove('code');   // ← NEW
  }
}