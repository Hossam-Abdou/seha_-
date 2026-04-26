import 'package:flutter/material.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'clinic_dashboard_screen.dart';
import 'clinic_schedule_screen.dart';
import 'clinic_patients_screen.dart';
import 'clinic_settings_screen.dart';
import 'package:untitled7/generated/assets.dart';

/// Main clinic shell — owns the BottomNavigationBar.
class ClinicBottomNavScreen extends StatefulWidget {
  const ClinicBottomNavScreen({super.key});

  @override
  State<ClinicBottomNavScreen> createState() => _ClinicBottomNavScreenState();
}

class _ClinicBottomNavScreenState extends State<ClinicBottomNavScreen> {
  int _index = 0;

  final _pages = const [
    ClinicDashboardScreen(),  // 0 — الرئيسية
    ClinicScheduleScreen(),   // 1 — الجدول
    ClinicPatientsScreen(),   // 2 — المرضى
    ClinicSettingsScreen(),   // 3 — الإعدادات
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: _ClinicBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

// ── Clinic Bottom Navigation Bar ──────────────────────────────────────────

class _ClinicBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _ClinicBottomNav({required this.index, required this.onTap});

  static const _items = [
    (Assets.iconsClinicNavDashboard, 'الرئيسية'),
    (Assets.iconsClinicNavSchedule,  'الجدول'),
    (Assets.iconsClinicNavPatients,  'المرضى'),
    (Assets.iconsClinicNavSettings,  'الإعدادات'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: const Color(0x1A1E3A8A))),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.of(context).padding.bottom + 8),
      child: Row(
        children: List.generate(_items.length, (i) => _ClinicNavItem(
          assetPath: _items[i].$1,
          label: _items[i].$2,
          isActive: index == i,
          onTap: () => onTap(i),
        )),
      ),
    );
  }
}

class _ClinicNavItem extends StatelessWidget {
  final String assetPath;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _ClinicNavItem({required this.assetPath, required this.label, this.isActive = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    const activeColor = AppColors.cPrimary;
    final color = isActive ? activeColor : AppColors.textHint;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(assetPath, width: 22, height: 22),
          const SizedBox(height: 3),
          Text(label, style: AppTextStyles.label.copyWith(color: color, fontSize: 10)),
        ]),
      ),
    );
  }
}
