// ignore_for_file: constant_identifier_names

/// Auto-generated translation key constants.
/// Usage: LocaleKeys.home_greeting.tr()
///
/// Works with easy_localization package.
/// Add to pubspec.yaml:
///   easy_localization: ^3.0.7
///
/// Then in main.dart:
///   EasyLocalization.ensureInitialized();
///   EasyLocalization(
///     supportedLocales: [Locale('ar'), Locale('en')],
///     path: 'assets/translations',
///     fallbackLocale: Locale('ar'),
///     child: MyApp(),
///   );

abstract class LocaleKeys {
  LocaleKeys._();

  // ── general ─────────────────────────────────────────────────────────────
  static const general_confirm  = 'general.confirm';
  static const general_cancel   = 'general.cancel';
  static const general_save     = 'general.save';
  static const general_back     = 'general.back';
  static const general_loading  = 'general.loading';
  static const general_error    = 'general.error';
  static const general_retry    = 'general.retry';
  static const general_viewAll  = 'general.viewAll';
  static const general_search   = 'general.search';
  static const general_today    = 'general.today';
  static const general_available= 'general.available';
  static const general_noData   = 'general.noData';

  // ── auth ─────────────────────────────────────────────────────────────────
  static const auth_welcome      = 'auth.welcome';
  static const auth_login        = 'auth.login';
  static const auth_phoneNumber  = 'auth.phoneNumber';
  static const auth_enterPhone   = 'auth.enterPhone';
  static const auth_sendOtp      = 'auth.sendOtp';
  static const auth_otpTitle     = 'auth.otpTitle';
  static const auth_enterOtp     = 'auth.enterOtp';
  static const auth_confirmLogin = 'auth.confirmLogin';
  static const auth_resendOtp    = 'auth.resendOtp';
  static const auth_noOtp        = 'auth.noOtp';
  static const auth_logout       = 'auth.logout';
  static const auth_termsNote    = 'auth.termsNote';

  // ── home ─────────────────────────────────────────────────────────────────
  static const home_greeting     = 'home.greeting';
  static const home_searchHint   = 'home.searchHint';
  static const home_specialties  = 'home.specialties';
  static const home_nearbyClinics= 'home.nearbyClinics';
  static const home_upcomingAppt = 'home.upcomingAppt';
  static const home_details      = 'home.details';

  // ── specialty ─────────────────────────────────────────────────────────────
  static const specialty_results             = 'specialty.results';
  static const specialty_filter_all          = 'specialty.filter.all';
  static const specialty_filter_nearest      = 'specialty.filter.nearest';
  static const specialty_filter_topRated     = 'specialty.filter.topRated';
  static const specialty_filter_availableToday = 'specialty.filter.availableToday';
  static const specialty_filter_femaleOnly   = 'specialty.filter.femaleOnly';
  static const specialty_sort                = 'specialty.sort';
  static const specialty_doctors             = 'specialty.doctors';

  // ── clinic ───────────────────────────────────────────────────────────────
  static const clinic_chooseDoctor    = 'clinic.chooseDoctor';
  static const clinic_availableTimes  = 'clinic.availableTimes';
  static const clinic_confirmContinue = 'clinic.confirmContinue';
  static const clinic_stars           = 'clinic.stars';
  static const clinic_years           = 'clinic.years';
  static const clinic_patients        = 'clinic.patients';

  // ── booking ───────────────────────────────────────────────────────────────
  static const booking_title         = 'booking.title';
  static const booking_subtitle      = 'booking.subtitle';
  static const booking_clinic        = 'booking.clinic';
  static const booking_doctor        = 'booking.doctor';
  static const booking_date          = 'booking.date';
  static const booking_time          = 'booking.time';
  static const booking_depositTitle  = 'booking.depositTitle';
  static const booking_amountRequired= 'booking.amountRequired';
  static const booking_paymentMethod = 'booking.paymentMethod';
  static const booking_depositNote   = 'booking.depositNote';
  static const booking_confirmPay    = 'booking.confirmPay';
  static const booking_currency      = 'booking.currency';

  // ── confirmation ─────────────────────────────────────────────────────────
  static const confirmation_title           = 'confirmation.title';
  static const confirmation_subtitle        = 'confirmation.subtitle';
  static const confirmation_bookingNumber   = 'confirmation.bookingNumber';
  static const confirmation_amountPaid      = 'confirmation.amountPaid';
  static const confirmation_viewAppointments= 'confirmation.viewAppointments';
  static const confirmation_backHome        = 'confirmation.backHome';

  // ── appointments ─────────────────────────────────────────────────────────
  static const appointments_title        = 'appointments.title';
  static const appointments_subtitle     = 'appointments.subtitle';
  static const appointments_upcoming     = 'appointments.upcoming';
  static const appointments_past         = 'appointments.past';
  static const appointments_cancelled    = 'appointments.cancelled';
  static const appointments_cancelBooking= 'appointments.cancelBooking';
  static const appointments_viewDetails  = 'appointments.viewDetails';
  static const appointments_noUpcoming   = 'appointments.noUpcoming';
  static const appointments_noPast       = 'appointments.noPast';
  static const appointments_noCancelled  = 'appointments.noCancelled';

  // ── appointmentDetails ────────────────────────────────────────────────────
  static const appointmentDetails_appointmentStatus      = 'appointmentDetails.appointmentStatus';
  static const appointmentDetails_confirmed              = 'appointmentDetails.confirmed';
  static const appointmentDetails_pending                = 'appointmentDetails.pending';
  static const appointmentDetails_done                   = 'appointmentDetails.done';
  static const appointmentDetails_cancelled              = 'appointmentDetails.cancelled';
  static const appointmentDetails_actions_call           = 'appointmentDetails.actions.call';
  static const appointmentDetails_actions_calendar       = 'appointmentDetails.actions.calendar';
  static const appointmentDetails_actions_share          = 'appointmentDetails.actions.share';
  static const appointmentDetails_actions_directions     = 'appointmentDetails.actions.directions';
  static const appointmentDetails_cancellationPolicy     = 'appointmentDetails.cancellationPolicy';
  static const appointmentDetails_policyLine1            = 'appointmentDetails.policyLine1';
  static const appointmentDetails_policyLine2            = 'appointmentDetails.policyLine2';
  static const appointmentDetails_cancelBtn              = 'appointmentDetails.cancelBtn';

  // ── status ────────────────────────────────────────────────────────────────
  static const status_confirmed = 'status.confirmed';
  static const status_pending   = 'status.pending';
  static const status_done      = 'status.done';
  static const status_cancelled = 'status.cancelled';

  // ── search ────────────────────────────────────────────────────────────────
  static const search_title          = 'search.title';
  static const search_hint           = 'search.hint';
  static const search_recentSearches = 'search.recentSearches';
  static const search_featuredClinics= 'search.featuredClinics';
  static const search_specialties    = 'search.specialties';

  // ── profile ───────────────────────────────────────────────────────────────
  static const profile_title              = 'profile.title';
  static const profile_totalAppointments  = 'profile.totalAppointments';
  static const profile_clinicsVisited     = 'profile.clinicsVisited';
  static const profile_upcomingCount      = 'profile.upcomingCount';
  static const profile_healthProfile      = 'profile.healthProfile';
  static const profile_bloodType          = 'profile.bloodType';
  static const profile_age                = 'profile.age';
  static const profile_allergies          = 'profile.allergies';
  static const profile_fullName           = 'profile.fullName';
  static const profile_phone              = 'profile.phone';
  static const profile_birthDate          = 'profile.birthDate';
  static const profile_paymentMethods     = 'profile.paymentMethods';
  static const profile_notifications      = 'profile.notifications';
  static const profile_language           = 'profile.language';
  static const profile_security           = 'profile.security';
  static const profile_medicalRecords     = 'profile.medicalRecords';
  static const profile_support            = 'profile.support';
  static const profile_editProfile        = 'profile.editProfile';
  static const profile_logout             = 'profile.logout';

  // ── editProfile ───────────────────────────────────────────────────────────
  static const editProfile_title          = 'editProfile.title';
  static const editProfile_subtitle       = 'editProfile.subtitle';
  static const editProfile_personalInfo   = 'editProfile.personalInfo';
  static const editProfile_healthInfo     = 'editProfile.healthInfo';
  static const editProfile_emergencyContact='editProfile.emergencyContact';
  static const editProfile_saveChanges    = 'editProfile.saveChanges';

  // ── medicalRecords ────────────────────────────────────────────────────────
  static const medicalRecords_title          = 'medicalRecords.title';
  static const medicalRecords_healthInfo     = 'medicalRecords.healthInfo';
  static const medicalRecords_previousVisits = 'medicalRecords.previousVisits';
  static const medicalRecords_visits         = 'medicalRecords.visits';

  // ── notifications ─────────────────────────────────────────────────────────
  static const notifications_title = 'notifications.title';

  // ── settings ─────────────────────────────────────────────────────────────
  static const settings_title               = 'settings.title';
  static const settings_account             = 'settings.account';
  static const settings_notificationsSection= 'settings.notificationsSection';
  static const settings_app                 = 'settings.app';
  static const settings_appointmentNotifs   = 'settings.appointmentNotifs';
  static const settings_smsNotifs           = 'settings.smsNotifs';
  static const settings_language            = 'settings.language';
  static const settings_privacySecurity     = 'settings.privacySecurity';
  static const settings_logout              = 'settings.logout';

  // ── payment ──────────────────────────────────────────────────────────────
  static const payment_title      = 'payment.title';
  static const payment_summary    = 'payment.summary';
  static const payment_depositFee = 'payment.depositFee';
  static const payment_total      = 'payment.total';
  static const payment_method     = 'payment.method';
  static const payment_payNow     = 'payment.payNow';
  static const payment_currency   = 'payment.currency';

  // ── specialties ──────────────────────────────────────────────────────────
  static const specialties_dentistry     = 'specialties.dentistry';
  static const specialties_ophthalmology = 'specialties.ophthalmology';
  static const specialties_cardiology    = 'specialties.cardiology';
  static const specialties_orthopedics   = 'specialties.orthopedics';
  static const specialties_neurology     = 'specialties.neurology';
  static const specialties_pediatrics    = 'specialties.pediatrics';
  static const specialties_general       = 'specialties.general';
  static const specialties_pulmonology   = 'specialties.pulmonology';
  static const specialties_dermatology   = 'specialties.dermatology';
  static const specialties_ent           = 'specialties.ent';
  static const specialties_laboratory    = 'specialties.laboratory';
  static const specialties_internal      = 'specialties.internal';

  // ── bottomNav ─────────────────────────────────────────────────────────────
  static const bottomNav_home         = 'bottomNav.home';
  static const bottomNav_appointments = 'bottomNav.appointments';
  static const bottomNav_search       = 'bottomNav.search';
  static const bottomNav_profile      = 'bottomNav.profile';
}
