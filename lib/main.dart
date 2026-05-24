import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'config/routes/routes.dart';
import 'config/routes/route_generator.dart';
import 'core/app_colors/app_colors.dart';
import 'core/notification_service.dart';
import 'features/auth/presentation/cubits/auth_cubit.dart';
import 'features/patient/presentation/cubits/patient_cubit.dart';
import 'features/clinic/presentation/cubits/clinic_cubit.dart';
import 'core/utils/app_bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Supabase init ─────────────────────────────────────────
  await Supabase.initialize(
    url: 'https://foayzwfdohqiqdvqzjtg.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZvYXl6d2Zkb2hxaXFkdnF6anRnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY4NjI5MzIsImV4cCI6MjA5MjQzODkzMn0.5BwhT1evzRhZ1Qq2gu23ZB49V0zqvpzA8MOxu5v7gs0',
  );




  // ── Local notifications init ──────────────────────────────
  await NotificationService.instance.init();

  // For returning users: if phone+password exist in prefs,
  // startListening() will sign into Supabase and subscribe automatically.
  // No restoreSession() needed — we use signInWithPassword instead.
  await NotificationService.instance.startListening();

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Set Bloc Observer
  Bloc.observer = AppBlocObserver();

  runApp(const MawaeediApp());
}

class MawaeediApp extends StatelessWidget {
  const MawaeediApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (context) => AuthCubit()),
        BlocProvider<PatientCubit>(create: (context) => PatientCubit()),
        BlocProvider<ClinicCubit>(create: (context) => ClinicCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'مواعيدي',

        // RTL — Arabic
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // Global theme
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: GoogleFonts.cairo().fontFamily,
          scaffoldBackgroundColor: AppColors.bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.pPrimary,
            primary: AppColors.pPrimary,
            surface: AppColors.card,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.text,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: GoogleFonts.cairo(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
            iconTheme: const IconThemeData(color: AppColors.pPrimary),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pPrimary,
              foregroundColor: AppColors.white,
              shape: const StadiumBorder(),
              elevation: 0,
              textStyle: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.bg,
            hintStyle: GoogleFonts.cairo(
              fontSize: 14,
              color: AppColors.textHint,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.pPrimary, width: 2),
            ),
          ),
          dividerColor: AppColors.border,
          dividerTheme: const DividerThemeData(
            color: AppColors.border,
            space: 1,
            thickness: 1,
          ),
        ),

        // Routes
        initialRoute: Routes.splashRoute,
        onGenerateRoute: RouteGenerator.getRoute,
      ),
    );
  }
}
