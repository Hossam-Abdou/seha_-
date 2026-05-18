import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

class PatientRegisterScreen extends StatefulWidget {
  const PatientRegisterScreen({super.key});

  @override
  State<PatientRegisterScreen> createState() => _PatientRegisterScreenState();
}

class _PatientRegisterScreenState extends State<PatientRegisterScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();
  
  String _selectedGender = 'Male';
  String _selectedBloodType = 'O+';
  bool _obscurePassword = true;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _genders = ['Male', 'Female'];

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _birthDateCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (_phoneCtrl.text.isEmpty || 
        _passwordCtrl.text.isEmpty || 
        _nameCtrl.text.isEmpty || 
        _birthDateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء تعبئة الحقول الإلزامية', style: TextStyle(fontFamily: 'Cairo'))),
      );
      return;
    }

    context.read<AuthCubit>().registerPatient(
      phone: _phoneCtrl.text,
      password: _passwordCtrl.text,
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      birthDate: _birthDateCtrl.text,
      gender: _selectedGender,
      bloodType: _selectedBloodType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess && state.role == 'patient') {
          Navigator.pushReplacementNamed(context, Routes.patientHome);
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
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            leading: AppBackButton(onTap: () => Navigator.pop(context)),
            title: Text('إنشاء حساب جديد', style: AppTextStyles.h4),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(color: AppColors.border, height: 1),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('الاسم الكامل *'),
                _buildTextField(_nameCtrl, 'أدخل اسمك الكامل'),
                
                _buildLabel('رقم الجوال *'),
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
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                      decoration: _inputDecoration('9XXXXXXX'),
                      style: AppTextStyles.body.copyWith(fontSize: 18, letterSpacing: 2),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),

                _buildLabel('كلمة المرور *'),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: _inputDecoration('أدخل كلمة المرور').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.textHint,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 16),

                _buildLabel('البريد الإلكتروني (اختياري)'),
                _buildTextField(_emailCtrl, 'example@mail.com', TextInputType.emailAddress),
                
                _buildLabel('تاريخ الميلاد *'),
                TextFormField(
                  controller: _birthDateCtrl,
                  readOnly: true,
                  decoration: _inputDecoration('YYYY-MM-DD').copyWith(
                    suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.pPrimary),
                  ),
                  style: AppTextStyles.body,
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors.pPrimary,
                              onPrimary: Colors.white,
                              onSurface: AppColors.text,
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.pPrimary,
                                textStyle: const TextStyle(fontFamily: 'Cairo'),
                              ),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (pickedDate != null) {
                      String formattedDate = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                      setState(() {
                        _birthDateCtrl.text = formattedDate;
                      });
                    }
                  },
                ),
                
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('الجنس *'),
                          DropdownButtonFormField<String>(
                            value: _selectedGender,
                            decoration: _inputDecoration(''),
                            items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g == 'Male' ? 'ذكر' : 'أنثى', style: AppTextStyles.body))).toList(),
                            onChanged: (val) => setState(() => _selectedGender = val!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('فصيلة الدم *'),
                          DropdownButtonFormField<String>(
                            value: _selectedBloodType,
                            decoration: _inputDecoration(''),
                            items: _bloodTypes.map((b) => DropdownMenuItem(value: b, child: Text(b, style: AppTextStyles.body))).toList(),
                            onChanged: (val) => setState(() => _selectedBloodType = val!),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                AppButton(label: 'تسجيل الحساب', isLoading: isLoading, onTap: _register),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      child: Text(text, style: AppTextStyles.h4.copyWith(fontSize: 14)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, [TextInputType type = TextInputType.text]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: _inputDecoration(hint),
      style: AppTextStyles.body,
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
    );
  }
}
