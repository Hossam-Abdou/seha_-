import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';

/// [Routes.login]
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _showOtp = false;
  bool _isLoading = false;
  final _phoneCtrl = TextEditingController();
  final _otpCtrls  = List.generate(4, (_) => TextEditingController());
  final _otpFocus  = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    _phoneCtrl.dispose();
    for (final c in _otpCtrls) c.dispose();
    for (final f in _otpFocus) f.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() { _isLoading = false; _showOtp = true; });
  }

  void _confirm() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.patientHome);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Header bar
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              right: 20, left: 20, bottom: 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(children: [
              AppBackButton(onTap: () => Navigator.pop(context)),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  _showOtp ? 'رمز التحقق' : 'تسجيل الدخول',
                  style: AppTextStyles.h4,
                ),
                Text(
                  _showOtp ? 'أدخل الرمز المرسل إلى جوالك' : 'أدخل رقم الجوال للمتابعة',
                  style: AppTextStyles.caption,
                ),
              ]),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: _showOtp ? _OtpStep(key: const ValueKey('otp'), controllers: _otpCtrls, focusNodes: _otpFocus, isLoading: _isLoading, onConfirm: _confirm)
                                : _PhoneStep(key: const ValueKey('phone'), controller: _phoneCtrl, isLoading: _isLoading, onSend: _sendOtp),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Phone step ────────────────────────────────────────────────

class _PhoneStep extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback? onSend;

  const _PhoneStep({super.key, required this.controller, required this.isLoading, this.onSend});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('رقم الجوال', style: AppTextStyles.h3),
        const SizedBox(height: 4),
        Text('سنرسل لك رمز تحقق مكون من 4 أرقام', style: AppTextStyles.bodySm),
        const SizedBox(height: 28),
        // Country + number row
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Text('🇰🇼 +965', style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
              decoration: const InputDecoration(hintText: '9XXXXXXX'),
              style: AppTextStyles.body.copyWith(fontSize: 18, letterSpacing: 2),
            ),
          ),
        ]),
        const SizedBox(height: 28),
        AppButton(label: 'إرسال رمز التحقق', isLoading: isLoading, onTap: onSend),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'بالمتابعة أنت توافق على شروط الاستخدام وسياسة الخصوصية',
            style: AppTextStyles.caption.copyWith(height: 1.6),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

// ── OTP step ──────────────────────────────────────────────────

class _OtpStep extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool isLoading;
  final VoidCallback? onConfirm;

  const _OtpStep({super.key, required this.controllers, required this.focusNodes, required this.isLoading, this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('رمز التحقق', style: AppTextStyles.h3),
        const SizedBox(height: 4),
        Text('أدخل الرمز المرسل إلى رقم جوالك', style: AppTextStyles.bodySm),
        const SizedBox(height: 28),
        // 4 OTP boxes
        Row(
          children: List.generate(4, (i) => Expanded(
            child: Container(
              margin: EdgeInsets.only(left: i < 3 ? 12 : 0),
              child: TextFormField(
                controller: controllers[i],
                focusNode: focusNodes[i],
                maxLength: 1,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.pPrimary),
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.pPrimary, width: 2),
                  ),
                ),
                onChanged: (v) {
                  if (v.isNotEmpty && i < 3) {
                    FocusScope.of(context).requestFocus(focusNodes[i + 1]);
                  } else if (v.isEmpty && i > 0) {
                    FocusScope.of(context).requestFocus(focusNodes[i - 1]);
                  }
                },
              ),
            ),
          )),
        ),
        const SizedBox(height: 28),
        AppButton(label: 'تأكيد ودخول', isLoading: isLoading, onTap: onConfirm),
        const SizedBox(height: 16),
        Center(
          child: RichText(
            text: TextSpan(
              text: 'لم تستلم الرمز؟  ',
              style: AppTextStyles.bodySm,
              children: [
                TextSpan(
                  text: 'إعادة الإرسال',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.pPrimary, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
