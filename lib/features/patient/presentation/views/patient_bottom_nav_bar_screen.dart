import 'package:flutter/material.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../config/routes/routes.dart';
import 'patient_home_screen.dart';
import 'appointments_screens.dart';
import 'patient_other_screens.dart';
import 'patient_profile_screen.dart';

/// Main patient shell — owns the BottomNavigationBar.
/// All 4 tabs live here via [IndexedStack].
/// Navigated to via [Routes.patientHome].
class PatientBottomNavBarScreen extends StatefulWidget {
  const PatientBottomNavBarScreen({super.key});

  @override
  State<PatientBottomNavBarScreen> createState() =>
      _PatientBottomNavBarScreenState();
}

class _PatientBottomNavBarScreenState extends State<PatientBottomNavBarScreen> {
  int _index = 0;

  final _pages = const [
    PatientHomeScreen(),          // index 0 — الرئيسية
    PatientAppointmentsScreen(),  // index 1 — مواعيدي
    PatientSearchScreen(),        // index 2 — بحث
    PatientProfileScreen(),       // index 3 — حسابي
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: PatientBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
