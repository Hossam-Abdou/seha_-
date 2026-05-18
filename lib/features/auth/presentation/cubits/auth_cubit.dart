import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_exceptions.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService _apiService;

  AuthCubit({ApiService? apiService})
      : _apiService = apiService ?? ApiService.instance,
        super(AuthInitial());

  /// Helper to ensure the ID is printed and persisted correctly
  Future<void> _handlePostAuth(Map<String, dynamic> response, String defaultRole) async {
    final prefs = await SharedPreferences.getInstance();

    // Extract ID and Role from response
    final String userId = response['user_id']?.toString() ?? '';
    final String role = response['role'] ?? defaultRole;

    // Explicitly save to SharedPreferences (Good practice even if ApiService does it)
    await prefs.setString('user_id', userId);
    await prefs.setString('role', role);

    // Print the saved ID for debugging as requested
    print('🔑 Logged in successfully!');
    print('📌 Saved User ID: ${prefs.getString('user_id')}');
    print('🎭 User Role: ${prefs.getString('role')}');

    emit(AuthSuccess(
      userId: userId,
      role: role,
    ));
  }

  Future<void> loginPatient(String phone, String password, {String code = "965"}) async {
    emit(AuthLoading());
    try {
      final response = await _apiService.loginPatient(phone: phone, password: password, code: code);
      await _handlePostAuth(response, 'patient');
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء تسجيل الدخول: ${e.toString()}'));
    }
  }

  Future<void> registerPatient({
    required String phone,
    required String password,
    required String name,
    required String email,
    required String birthDate,
    required String gender,
    required String bloodType,
    String code = "965",
  }) async {
    emit(AuthLoading());
    try {
      final response = await _apiService.registerPatient(
        phone: phone,
        password: password,
        name: name,
        email: email,
        birthDate: birthDate,
        gender: gender,
        bloodType: bloodType,
        code: code,
      );

      // The register API usually returns the user data,
      // but if your API requires a separate login call after registration:
      await loginPatient(phone, password, code: code);
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء التسجيل'));
    }
  }

  Future<void> loginClinic(String phone, String password, {String code = "965"}) async {
    emit(AuthLoading());
    try {
      final response = await _apiService.loginClinic(phone: phone, password: password, code: code);
      await _handlePostAuth(response, 'clinic');
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع'));
    }
  }

  Future<void> registerClinic({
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
    emit(AuthLoading());
    try {
      await _apiService.registerClinic(
        phone: phone,
        password: password,
        name: name,
        code: code,
        specialtyId: specialtyId,
        email: email,
        location: location,
        area: area,
        addressDetails: addressDetails,
        price: price,
        about: about,
      );
      await loginClinic(phone, password, code: code);
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء التسجيل'));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await _apiService.logout();
      print('🚪 User logged out. Local data cleared.');
      emit(AuthInitial());
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء تسجيل الخروج'));
    }
  }
}