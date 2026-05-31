import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import 'package:untitled7/generated/assets.dart';

/// الشاشة الترحيبية المحدثة - عافيتك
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
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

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
      backgroundColor: Colors.white, // خلفية بيضاء نقية مريحة للعين تبرز الشعار اللامع
      body: Stack(
        children: [
          // تأثير إضاءة خلفي علوي خفيف وناعم (Cinematic Ambient Light)
          Positioned(
            top: -150,
            left: MediaQuery.of(context).size.width * 0.1,
            right: MediaQuery.of(context).size.width * 0.1,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // استخدام لون هادئ من درجات الـ Light المتناسقة مع شعارك الأخضر
                color: AppColors.pLight.withOpacity(0.4),
              ),
            ),
          ),

          // محتوى المنتصف الرئيسي
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // عرض الشعار مباشرة كبطل أساسي للشاشة وبحجم مريح ومفتوح دون حواف تقيده
                      Image.asset(
                        Assets.afyatik,
                        width: MediaQuery.of(context).size.width * 0.65, // يغطي 65% من عرض الشاشة ليكون واضحاً جداً
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 16),

                      // الوصف الإضافي بتنسيق محاذي ومنظم
                      Text(
                        'حجز المواعيد الطبية في الكويت بكل سهولة وأمان',
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      // مؤشر التحميل بتصميم عصري وألوان متناسقة مع الهوية
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0D6E6E)), // لون طبي متميز ومتناسق مع الشعار
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // نص الحقوق أو اسم المشروع في الأسفل بشكل جمالي هادئ
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fade,
              child: Center(
                child: Text(
                  'تطبيق مواعيدي الطبي © ٢٠٢٦',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: Colors.black38,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}