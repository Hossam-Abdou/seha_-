import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/notification_service.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService _apiService;

  AuthCubit({ApiService? apiService})
      : _apiService = apiService ?? ApiService.instance,
        super(AuthInitial());

  Future<void> _handlePostAuth(Map<String, dynamic> response, String defaultRole) async {
    final prefs = await SharedPreferences.getInstance();

    final String userId = response['user_id']?.toString() ?? '';
    final String role   = response['role']?.toString()    ?? defaultRole;

    await prefs.setString('user_id', userId);
    await prefs.setString('role',    role);

    debugPrint('🔑 Logged in  user_id=$userId  role=$role');

    // Start Realtime listener — _signIntoSupabase() inside will use
    // the phone+code+password already saved by ApiService._saveLoginPrefs()
    await NotificationService.instance.startListening();

    emit(AuthSuccess(userId: userId, role: role));
  }

  // ── Patient login ─────────────────────────────────────────
  Future<void> loginPatient(String phone, String password, {String code = "965"}) async {
    emit(AuthLoading());
    try {
      // Save password BEFORE calling login so _signIntoSupabase() can use it
      // even if startListening() races ahead
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('password', password);

      final response = await _apiService.loginPatient(
        phone: phone, password: password, code: code,
      );
      await _handlePostAuth(response, 'patient');
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء تسجيل الدخول: ${e.toString()}'));
    }
  }

  // ── Patient register ──────────────────────────────────────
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
      await _apiService.registerPatient(
        phone: phone, password: password, name: name,
        email: email, birthDate: birthDate,
        gender: gender, bloodType: bloodType, code: code,
      );
      // Login immediately after register to get access_token
      await loginPatient(phone, password, code: code);
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء التسجيل'));
    }
  }

  // ── Clinic login ──────────────────────────────────────────
  Future<void> loginClinic(String phone, String password, {String code = "965"}) async {
    emit(AuthLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('password', password);

      final response = await _apiService.loginClinic(
        phone: phone, password: password, code: code,
      );
      await _handlePostAuth(response, 'clinic');
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع'));
    }
  }

  // ── Clinic register ───────────────────────────────────────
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
        phone: phone, password: password, name: name, code: code,
        specialtyId: specialtyId, email: email, location: location,
        area: area, addressDetails: addressDetails, price: price, about: about,
      );
      await loginClinic(phone, password, code: code);
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء التسجيل'));
    }
  }

  // ── Logout ────────────────────────────────────────────────
  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await NotificationService.instance.stopListening();
      await _apiService.logout();

      // Clear password too
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('password');

      debugPrint('🚪 Logged out');
      emit(AuthInitial());
    } catch (e) {
      emit(AuthError('حدث خطأ أثناء تسجيل الخروج'));
    }
  }
}