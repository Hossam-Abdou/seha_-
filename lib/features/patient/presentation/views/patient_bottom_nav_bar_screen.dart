import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../cubits/patient_cubit.dart';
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
  final int initialIndex;
  const PatientBottomNavBarScreen({super.key, this.initialIndex = 0});

  @override
  State<PatientBottomNavBarScreen> createState() =>
      _PatientBottomNavBarScreenState();
}

class _PatientBottomNavBarScreenState extends State<PatientBottomNavBarScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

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
        onTap: (i) async {
          setState(() => _index = i);
          if (i == 1) {
             final prefs = await SharedPreferences.getInstance();
             final userId = prefs.getString('user_id');
             if (userId != null && mounted) {
                context.read<PatientCubit>().fetchAppointments(userId);
             }
          }
        },
      ),
    );
  }
}
