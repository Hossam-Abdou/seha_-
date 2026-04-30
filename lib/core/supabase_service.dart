// import 'package:supabase_flutter/supabase_flutter.dart';
//
// /// Global Supabase client accessor
// final supabase = Supabase.instance.client;
//
// class SupabaseService {
//   SupabaseService._();
//
//   // ── Current user ─────────────────────────────────────────
//   static User? get currentUser => supabase.auth.currentUser;
//   static bool get isLoggedIn => currentUser != null;
//
//   // ─────────────────────────────────────────────────────────
//   // PATIENT AUTH  (email/password — phone stored in profile)
//   // ─────────────────────────────────────────────────────────
//
//   /// Register a new patient with phone → stored as email trick:
//   /// phone number becomes  "966XXXXXXXX@mawaeedi.app"
//   static Future<AuthResponse> registerPatient({
//     required String phone,
//     required String password,
//   }) async {
//     final email = _phoneToEmail(phone);
//     final res = await supabase.auth.signUp(
//       email: email,
//       password: password,
//       data: {'role': 'patient', 'phone': phone},
//     );
//     // Create patient profile row
//     if (res.user != null) {
//       await supabase.from('patients').upsert({
//         'id': res.user!.id,
//         'phone': phone,
//         'created_at': DateTime.now().toIso8601String(),
//       });
//     }
//     return res;
//   }
//
//   /// Login existing patient
//   static Future<AuthResponse> loginPatient({
//     required String phone,
//     required String password,
//   }) async {
//     final email = _phoneToEmail(phone);
//     return supabase.auth.signInWithPassword(
//       email: email,
//       password: password,
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────
//   // CLINIC AUTH
//   // ─────────────────────────────────────────────────────────
//
//   /// Register a new clinic
//   static Future<AuthResponse> registerClinic({
//     required String phone,
//     required String password,
//   }) async {
//     final email = _phoneToEmail(phone, isClinic: true);
//     final res = await supabase.auth.signUp(
//       email: email,
//       password: password,
//       data: {'role': 'clinic', 'phone': phone},
//     );
//     if (res.user != null) {
//       await supabase.from('clinics').upsert({
//         'id': res.user!.id,
//         'phone': phone,
//         'created_at': DateTime.now().toIso8601String(),
//       });
//     }
//     return res;
//   }
//
//   /// Login existing clinic
//   static Future<AuthResponse> loginClinic({
//     required String phone,
//     required String password,
//   }) async {
//     final email = _phoneToEmail(phone, isClinic: true);
//     return supabase.auth.signInWithPassword(
//       email: email,
//       password: password,
//     );
//   }
//
//   // ─────────────────────────────────────────────────────────
//   // SIGN OUT
//   // ─────────────────────────────────────────────────────────
//   static Future<void> signOut() async {
//     await supabase.auth.signOut();
//   }
//
//   // ─────────────────────────────────────────────────────────
//   // HELPERS
//   // ─────────────────────────────────────────────────────────
//   static String _phoneToEmail(String phone, {bool isClinic = false}) {
//     final prefix = isClinic ? 'clinic' : 'patient';
//     // Remove any non-digits
//     final digits = phone.replaceAll(RegExp(r'\D'), '');
//     return '$prefix.$digits@mawaeedi.app';
//   }
// }
