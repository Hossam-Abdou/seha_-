import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubits/clinic_cubit.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ChangeClinicPasswordScreen
// Calls POST /auth/change-password/clinic
// ─────────────────────────────────────────────────────────────────────────────
class ChangeClinicPasswordScreen extends StatefulWidget {
  const ChangeClinicPasswordScreen({super.key});

  @override
  State<ChangeClinicPasswordScreen> createState() =>
      _ChangeClinicPasswordScreenState();
}

class _ChangeClinicPasswordScreenState extends State<ChangeClinicPasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl     = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showCurrent = false;
  bool _showNew     = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    // Basic client check — passwords must match
    if (_newCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة المرور الجديدة وتأكيدها غير متطابقتين',
              style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
          shape: StadiumBorder(),
        ),
      );
      return;
    }

    context.read<ClinicCubit>().changeClinicPassword(
      currentPassword: _currentCtrl.text.trim(),
      newPassword: _newCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClinicCubit, ClinicState>(
      listener: (context, state) {
        if (state is ClinicActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(
                      fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.green,
              behavior: SnackBarBehavior.floating,
              shape: const StadiumBorder(),
            ),
          );
          Navigator.pop(context);
        } else if (state is ClinicError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(
                      fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.red,
              behavior: SnackBarBehavior.floating,
              shape: const StadiumBorder(),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.cPrimary, AppColors.cAccent],
                  ),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 12,
                  bottom: 32,
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      GhostBackButton(onTap: () => Navigator.pop(context)),
                      const Spacer(),
                    ]),
                    const SizedBox(height: 20),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.35), width: 2),
                      ),
                      child: const Center(
                          child: Icon(Icons.lock_outline_rounded,
                              color: Colors.white, size: 28)),
                    ),
                    const SizedBox(height: 14),
                    const Text('تغيير كلمة المرور',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      'سيتم التحقق من كلمة المرور الحالية قبل التغيير',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.75)),
                    ),
                  ],
                ),
              ),
            ),

            // ── Form ────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Security info card
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.pMid),
                    ),
                    child: Row(children: [
                      const Icon(Icons.security_rounded,
                          color: AppColors.cPrimary, size: 18),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'يجب أن تكون كلمة المرور الجديدة 8 أحرف على الأقل وتختلف عن الحالية',
                          style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: AppColors.cPrimary,
                              height: 1.5),
                        ),
                      ),
                    ]),
                  ),

                  // Fields card
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      // Current password
                      _PasswordField(
                        label: 'كلمة المرور الحالية',
                        controller: _currentCtrl,
                        showPassword: _showCurrent,
                        onToggle: () =>
                            setState(() => _showCurrent = !_showCurrent),
                        isLast: false,
                      ),
                      const Divider(height: 1, color: Color(0x0F000000)),

                      // New password
                      _PasswordField(
                        label: 'كلمة المرور الجديدة',
                        controller: _newCtrl,
                        showPassword: _showNew,
                        onToggle: () => setState(() => _showNew = !_showNew),
                        isLast: false,
                      ),
                      const Divider(height: 1, color: Color(0x0F000000)),

                      // Confirm new password
                      _PasswordField(
                        label: 'تأكيد كلمة المرور الجديدة',
                        controller: _confirmCtrl,
                        showPassword: _showConfirm,
                        onToggle: () =>
                            setState(() => _showConfirm = !_showConfirm),
                        isLast: true,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 24),

                  // Save button
                  BlocBuilder<ClinicCubit, ClinicState>(
                    builder: (context, state) {
                      final loading = state is ClinicLoading;
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cPrimary,
                            disabledBackgroundColor: AppColors.pMid,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white),
                                )
                              : const Text('تغيير كلمة المرور',
                                  style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable password field ───────────────────────────────
class _PasswordField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool showPassword;
  final VoidCallback onToggle;
  final bool isLast;

  const _PasswordField({
    required this.label,
    required this.controller,
    required this.showPassword,
    required this.onToggle,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textHint)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: !showPassword,
          textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
          style: const TextStyle(
              fontFamily: 'Cairo', fontSize: 15, color: AppColors.text),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: const TextStyle(
                fontFamily: 'Cairo', color: AppColors.textHint, fontSize: 16),
            filled: true,
            fillColor: AppColors.bg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.cPrimary, width: 1.5)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textHint,
                size: 20,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
