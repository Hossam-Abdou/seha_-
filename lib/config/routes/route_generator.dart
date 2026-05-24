import 'package:flutter/material.dart';
import '../../features/clinic/presentation/views/update_doctor_schedule_screen.dart';
import '../../features/clinic/presentation/views/change_clinic_password_screen.dart';
import '../../features/clinic/presentation/views/edit_clinic_profile_screen.dart';
import 'package:untitled7/config/routes/routes.dart';
import '../../data/models/appointment_model.dart';

// ── Patient views ─────────────────────────────────────────────────────────
import '../../core/widgets/app_widgets.dart';
import '../../features/clinic/presentation/views/add_medical_record_screen.dart';
import '../../data/models/medical_record_model.dart';
import '../../features/notifications/presentation/views/clinic_notification_screen.dart';
import '../../features/notifications/presentation/views/patient_notification_screen.dart';
import '../../features/patient/presentation/views/medical_record_details_screen.dart';
import '../../features/patient/presentation/views/medical_record_screen.dart';
import '../../features/patient/presentation/views/splash_screen.dart';
import '../../features/patient/presentation/views/user_type_screen.dart';
import '../../features/patient/presentation/views/login_screen.dart';
import '../../features/patient/presentation/views/patient_register_screen.dart';
import '../../features/patient/presentation/views/patient_bottom_nav_bar_screen.dart';
import '../../features/patient/presentation/views/specialty_screen.dart';
import '../../features/patient/presentation/views/clinic_details_screen.dart';
import '../../features/patient/presentation/views/booking_screens.dart';
import '../../features/patient/presentation/views/appointments_screens.dart';
import '../../features/patient/presentation/views/patient_other_screens.dart';
import '../../features/patient/presentation/views/patient_profile_screen.dart';

// ── Clinic views ──────────────────────────────────────────────────────────
import '../../features/clinic/presentation/views/clinic_login_screen.dart';
import '../../features/clinic/presentation/views/clinic_register_screen.dart';
import '../../features/clinic/presentation/views/clinic_bottom_nav_screen.dart';
import '../../features/clinic/presentation/views/clinic_patients_screen.dart';
import '../../features/clinic/presentation/views/clinic_other_screens.dart';
import '../../features/clinic/presentation/views/clinic_doctor_details_screen.dart';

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
      
      case Routes.patientRegister:
        return _page(const PatientRegisterScreen());

    // ── Patient Main (bottom nav shell) ──────────────────────────
      case Routes.patientHome:
        final int index = settings.arguments is int ? settings.arguments as int : 0;
        return _page(PatientBottomNavBarScreen(initialIndex: index));

    // ── Patient Detail Screens ────────────────────────────────────
      case Routes.specialtyScreen:
        String specialty = '';
        String specialtyId = '';
        if (settings.arguments is String) {
          specialty = settings.arguments as String;
        } else if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          specialty = args['name']?.toString() ?? '';
          specialtyId = args['id']?.toString() ?? '';
        }
        return _page(SpecialtyScreen(specialty: specialty, specialtyId: specialtyId));

      case Routes.clinicDetails:
        final String clinicId = settings.arguments as String? ?? '';
        return _page(ClinicDetailsScreen(clinicId: clinicId));

      case Routes.bookAppointment:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _page(BookAppointmentScreen(
          clinicId: args['clinicId']?.toString() ?? '',
          doctorId: args['doctorId']?.toString() ?? '',
          date: args['date']?.toString() ?? '',
          time: args['time']?.toString() ?? '',
        ));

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
        final String recordId = settings.arguments as String? ?? '';
        return _page(MedicalRecordDetailScreen(recordId: recordId));

      case Routes.payment:
        final String appointmentId = settings.arguments as String? ?? '';
        return _page(PaymentScreen(appointmentId: appointmentId));

    // ── Clinic Auth ──────────────────────────────────────────────
      case Routes.clinicLogin:
        return _page(const ClinicLoginScreen());

      case Routes.clinicRegister:
        return _page(const ClinicRegisterScreen());

    // ── Clinic Main (bottom nav shell) ────────────────────────────
      case Routes.clinicHome:
        return _page(const ClinicBottomNavScreen());

    // ── Clinic Detail Screens ─────────────────────────────────────
      case Routes.clinicPatientDetail:
        if (settings.arguments is Map) {
          final args = settings.arguments as Map;
          return _page(ClinicPatientDetailScreen(
            patientId: args['patientId'] as String? ?? '',
            initialStatus: args['status'] is ApptStatus 
                ? args['status'] as ApptStatus 
                : ApptStatusX.fromString(args['status']?.toString() ?? ''),
            appointment: args['appointment'] as AppointmentModel?,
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

      case Routes.clinicDoctorDetails:
        final String doctorId = settings.arguments as String? ?? '';
        return _page(ClinicDoctorDetailsScreen(doctorId: doctorId));

      case Routes.addMedicalRecord:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _page(AddMedicalRecordScreen(
          patientId:   args['patientId']?.toString() ?? '',
          patientName: args['patientName']?.toString() ?? '',
        ));
      case Routes.updateDoctorSchedule:
        final doctor = settings.arguments as dynamic;
        return _page(UpdateDoctorScheduleScreen(doctor: doctor));

      case Routes.editClinicProfile:
        final clinic = settings.arguments as dynamic;
        return _page(EditClinicProfileScreen(clinic: clinic));

      case Routes.changeClinicPassword:
        return _page(const ChangeClinicPasswordScreen());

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