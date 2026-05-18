import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

class ClinicLoginScreen extends StatefulWidget {
  const ClinicLoginScreen({super.key});
  @override
  State<ClinicLoginScreen> createState() => _ClinicLoginScreenState();
}

class _ClinicLoginScreenState extends State<ClinicLoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (_phoneCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال رقم الجوال وكلمة المرور', style: TextStyle(fontFamily: 'Cairo'))),
      );
      return;
    }
    context.read<AuthCubit>().loginClinic(_phoneCtrl.text, _passwordCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess && state.role == 'clinic') {
          Navigator.pushReplacementNamed(context, Routes.clinicHome);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo'))),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.white,
          body: Column(children: [
            // ── Blue gradient header ────────────────────────
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.cPrimary, AppColors.cAccent],
                ),
              ),
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, right: 20, left: 20, bottom: 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  GhostBackButton(onTap: () => Navigator.pop(context)),
                  const Spacer(),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5)),
                    child: Center(
                      child: Image.asset(Assets.iconsClinicHospital, width: 28, height: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('دخول العيادة', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('أدخل رقم جوال العيادة وكلمة المرور', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                  ]),
                ]),
              ]),
            ),

            // ── Form body ───────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('رقم جوال العيادة', style: AppTextStyles.h3),
                    const SizedBox(height: 12),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.sm), border: Border.all(color: AppColors.border, width: 1.5)),
                        child: Text('🇰🇼 +965', style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr, textAlign: TextAlign.left,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                        decoration: const InputDecoration(hintText: '2XXXXXXX'),
                        style: AppTextStyles.body.copyWith(fontSize: 18, letterSpacing: 2),
                      )),
                    ]),
                    const SizedBox(height: 24),
                    
                    Text('كلمة المرور', style: AppTextStyles.h3),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'أدخل كلمة المرور',
                        filled: true,
                        fillColor: AppColors.bg,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.textHint,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
                        ),
                      ),
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 28),

                    AppButton(label: 'دخول لوحة التحكم', isLoading: isLoading, onTap: _login, bg: AppColors.cPrimary),
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(context, Routes.clinicRegister),
                        child: RichText(
                          text: TextSpan(
                            text: 'ليس لديك حساب عيادة؟ ',
                            style: AppTextStyles.bodySm,
                            children: [
                              TextSpan(
                                text: 'سجل عيادتك الآن',
                                style: AppTextStyles.bodySm.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}
