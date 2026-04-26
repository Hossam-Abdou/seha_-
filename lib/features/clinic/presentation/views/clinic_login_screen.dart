import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

/// [Routes.clinicLogin]
class ClinicLoginScreen extends StatefulWidget {
  const ClinicLoginScreen({super.key});
  @override
  State<ClinicLoginScreen> createState() => _ClinicLoginScreenState();
}

class _ClinicLoginScreenState extends State<ClinicLoginScreen> {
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
    Navigator.pushReplacementNamed(context, Routes.clinicHome);
  }

  @override
  Widget build(BuildContext context) {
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
              AppBackButton(onTap: () => Navigator.pop(context)),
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
                Text(_showOtp ? 'رمز التحقق' : 'دخول العيادة', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                Text(_showOtp ? 'أدخل الرمز المرسل إلى الجوال' : 'أدخل رقم جوال العيادة للمتابعة', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
              ]),
            ]),
          ]),
        ),

        // ── Form body ───────────────────────────────────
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
              child: _showOtp
                  ? _OtpStep(key: const ValueKey('otp'), controllers: _otpCtrls, focusNodes: _otpFocus, isLoading: _isLoading, onConfirm: _confirm)
                  : _PhoneStep(key: const ValueKey('phone'), controller: _phoneCtrl, isLoading: _isLoading, onSend: _sendOtp),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PhoneStep extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback? onSend;
  const _PhoneStep({super.key, required this.controller, required this.isLoading, this.onSend});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('رقم جوال العيادة', style: AppTextStyles.h3),
      const SizedBox(height: 4),
      Text('سنرسل رمز تحقق لتأكيد هويتك', style: AppTextStyles.bodySm),
      const SizedBox(height: 28),
      Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.sm), border: Border.all(color: AppColors.border, width: 1.5)),
          child: Text('🇰🇼 +965', style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        Expanded(child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr, textAlign: TextAlign.left,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
          decoration: const InputDecoration(hintText: '2XXXXXXX'),
          style: AppTextStyles.body.copyWith(fontSize: 18, letterSpacing: 2),
        )),
      ]),
      const SizedBox(height: 28),
      AppButton(label: 'إرسال رمز التحقق', isLoading: isLoading, onTap: onSend, bg: AppColors.cPrimary),
    ]);
  }
}

class _OtpStep extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool isLoading;
  final VoidCallback? onConfirm;
  const _OtpStep({super.key, required this.controllers, required this.focusNodes, required this.isLoading, this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('رمز التحقق', style: AppTextStyles.h3),
      const SizedBox(height: 4),
      Text('أدخل الرمز المرسل إلى جوال العيادة', style: AppTextStyles.bodySm),
      const SizedBox(height: 28),
      Row(children: List.generate(4, (i) => Expanded(
        child: Container(
          margin: EdgeInsets.only(left: i < 3 ? 12 : 0),
          child: TextFormField(
            controller: controllers[i], focusNode: focusNodes[i],
            maxLength: 1, keyboardType: TextInputType.number, textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.cPrimary),
            decoration: InputDecoration(
              counterText: '', contentPadding: const EdgeInsets.symmetric(vertical: 16),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm), borderSide: const BorderSide(color: AppColors.cPrimary, width: 2)),
            ),
            onChanged: (v) {
              if (v.isNotEmpty && i < 3) FocusScope.of(context).requestFocus(focusNodes[i + 1]);
              else if (v.isEmpty && i > 0) FocusScope.of(context).requestFocus(focusNodes[i - 1]);
            },
          ),
        ),
      ))),
      const SizedBox(height: 28),
      AppButton(label: 'دخول لوحة التحكم', isLoading: isLoading, onTap: onConfirm, bg: AppColors.cPrimary),
      const SizedBox(height: 16),
      Center(child: RichText(text: TextSpan(
        text: 'لم تستلم الرمز؟  ', style: AppTextStyles.bodySm,
        children: [TextSpan(text: 'إعادة الإرسال', style: AppTextStyles.bodySm.copyWith(color: AppColors.cPrimary, fontWeight: FontWeight.w700))],
      ))),
    ]);
  }
}
