class ApiConstants {
  // Base URL
  static const String baseUrl =
      'https://foayzwfdohqiqdvqzjtg.supabase.co/functions/v1/quick-handler';

  // API Key
  static const String apiKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZvYXl6d2Zkb2hxaXFkdnF6anRnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY4NjI5MzIsImV4cCI6MjA5MjQzODkzMn0.5BwhT1evzRhZ1Qq2gu23ZB49V0zqvpzA8MOxu5v7gs0';

  // Endpoints
  // Auth Patient
  static const String registerPatient = '/auth/register/patient';
  static const String loginPatient = '/auth/login/patient';

  // Auth Clinic
  static const String registerClinic = '/auth/register/clinic';
  static const String loginClinic = '/auth/login/clinic';

  // General & Patients
  static const String specialties = '/specialties';
  static const String clinics = '/clinics';
  static const String doctors = '/doctors';
  static const String appointments = '/appointments';
  static const String patients = '/patients';
  static const String medicalRecords = '/medical-records';
  static const String clinicStats = '/clinic-stats';
  static const String clinicHome = '/clinic-home';
  static const String clinicPatient = '/clinic-patient';
  static const String slots = '/doctors/slots';
  static const String appointmentsByDate = '/appointments/by-date';
  static const String patientHome = '/patient-home';
  static const String patientRecords = '/patient-records';
  static const String changePasswordClinic = '/auth/change-password/clinic';
  static const String changePasswordPatient = '/auth/change-password/patient';
  static const String doctorSchedule = '/doctors'; // append /:id/schedule
}
