import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import 'package:untitled7/generated/assets.dart';

/// Initial splash screen.
/// Auto-navigates to [Routes.patientHome] after 2 seconds.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>    _fade;
  late Animation<double>    _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    // ── Check for a saved session ────────────────────────────
    final prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString('user_id');
    final String? role   = prefs.getString('role');

    if (!mounted) return;

    if (userId != null && userId.isNotEmpty && role != null) {
      if (role == 'clinic') {
        Navigator.pushReplacementNamed(context, Routes.clinicHome);
      } else {
        Navigator.pushReplacementNamed(context, Routes.patientHome);
      }
    } else {
      Navigator.pushReplacementNamed(context, Routes.userType);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -80, right: -80,
              child: Container(
                width: 280, height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -60, left: -60,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ),
              ),
            ),
            // Center content
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo box
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child:  Center(
                          child: Image.asset(Assets.svgAppLogoMedicalCross, width: 52, height: 52),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'مواعيدي',
                        style: GoogleFonts.cairo(
                          fontSize: 36, fontWeight: FontWeight.w900,
                          color: Colors.white, letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'حجز المواعيد الطبية في الكويت\nبكل سهولة وأمان',
                        style: GoogleFonts.cairo(fontSize: 15, color: Colors.white70, height: 1.6),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      // Feature pills
                      Wrap(
                        spacing: 10, runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: ['⚡ حجز فوري', '💳 دفع آمن', '🔔 تذكيرات']
                            .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                                  ),
                                  child: Text(t, style: GoogleFonts.cairo(fontSize: 12, color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w700)),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 52),
                      // Loading indicator
                      SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
