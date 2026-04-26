import 'package:flutter/material.dart';
import 'package:untitled7/config/routes/routes.dart';

// ── Patient views ─────────────────────────────────────────────────────────
import '../../core/widgets/app_widgets.dart';
import '../../features/patient/presentation/model/mdeical_record_model.dart';
import '../../features/patient/presentation/views/medical_record_details_screen.dart';
import '../../features/patient/presentation/views/medical_record_screen.dart';
import '../../features/patient/presentation/views/splash_screen.dart';
import '../../features/patient/presentation/views/user_type_screen.dart';
import '../../features/patient/presentation/views/login_screen.dart';
import '../../features/patient/presentation/views/patient_bottom_nav_bar_screen.dart';
import '../../features/patient/presentation/views/specialty_screen.dart';
import '../../features/patient/presentation/views/clinic_details_screen.dart';
import '../../features/patient/presentation/views/booking_screens.dart';
import '../../features/patient/presentation/views/appointments_screens.dart';
import '../../features/patient/presentation/views/patient_other_screens.dart';
import '../../features/patient/presentation/views/patient_profile_screen.dart';

// ── Clinic views ──────────────────────────────────────────────────────────
import '../../features/clinic/presentation/views/clinic_login_screen.dart';
import '../../features/clinic/presentation/views/clinic_bottom_nav_screen.dart';
import '../../features/clinic/presentation/views/clinic_patients_screen.dart';
import '../../features/clinic/presentation/views/clinic_other_screens.dart';

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {

    // ── Splash & User Type ───────────────────────────────────────
      case Routes.splashRoute:
        return _page(const SplashScreen());

      case Routes.userType:
        return _page(const UserTypeScreen());

    // ── Patient Auth ─────────────────────────────────────────────
      case Routes.login:
        return _page(const LoginScreen());

    // ── Patient Main (bottom nav shell) ──────────────────────────
      case Routes.patientHome:
        return _page(const PatientBottomNavBarScreen());

    // ── Patient Detail Screens ────────────────────────────────────
      case Routes.specialtyScreen:
        final String specialty = settings.arguments as String? ?? '';
        return _page(SpecialtyScreen(specialty: specialty));

      case Routes.clinicDetails:
        final String clinicId = settings.arguments as String? ?? '';
        return _page(ClinicDetailsScreen(clinicId: clinicId));

      case Routes.bookAppointment:
        final String clinicId = settings.arguments as String? ?? '';
        return _page(BookAppointmentScreen(clinicId: clinicId));

      case Routes.appointmentConfirmation:
        final String appointmentId = settings.arguments as String? ?? '';
        return _page(AppointmentConfirmationScreen(appointmentId: appointmentId));

      case Routes.appointmentDetails:
        final String appointmentId = settings.arguments as String? ?? '';
        return _page(AppointmentDetailsScreen(appointmentId: appointmentId));

      case Routes.patientNotifications:
        return _page(const PatientNotificationsScreen());

      case Routes.patientProfileEdit:
        return _page(const PatientProfileEditScreen());

      case Routes.patientSettings:
        return _page(const PatientSettingsScreen());

      case Routes.medicalRecords:
        return _page(const MedicalRecordsScreen());

      case Routes.medicalRecordDetail:
        final record = settings.arguments as MedicalRecordModel;
        return _page(MedicalRecordDetailScreen(record: record));

      case Routes.payment:
        final String appointmentId = settings.arguments as String? ?? '';
        return _page(PaymentScreen(appointmentId: appointmentId));

    // ── Clinic Auth ──────────────────────────────────────────────
      case Routes.clinicLogin:
        return _page(const ClinicLoginScreen());

    // ── Clinic Main (bottom nav shell) ────────────────────────────
      case Routes.clinicHome:
        return _page(const ClinicBottomNavScreen());

    // ── Clinic Detail Screens ─────────────────────────────────────
      case Routes.clinicPatientDetail:
        if (settings.arguments is Map) {
          final args = settings.arguments as Map;
          return _page(ClinicPatientDetailScreen(
            patientId: args['id'] as String? ?? '',
            initialStatus: args['status'] as ApptStatus,
          ));
        }
        final String patientId = settings.arguments as String? ?? '';
        return _page(ClinicPatientDetailScreen(patientId: patientId));

      case Routes.clinicReports:
        return _page(const ClinicReportsScreen());

      case Routes.clinicHours:
        return _page(const ClinicHoursScreen());

      case Routes.clinicAddDoctor:
        return _page(const ClinicAddDoctorScreen());

      case Routes.clinicNotifications:
        return _page(const ClinicNotificationsScreen());

      default:
        return _undefinedRoute();
    }
  }

  /// Slide + fade transition — RTL-aware (slides from left)
  static PageRouteBuilder _page(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final slide = Tween<Offset>(
          begin: const Offset(-1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOutQuart)).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 420),
    );
  }

  static Route<dynamic> _undefinedRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('الصفحة غير موجودة')),
        body: const Center(child: Text('No Route Found', style: TextStyle(fontFamily: 'Cairo'))),
      ),
    );
  }
}