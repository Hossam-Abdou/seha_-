import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';
import '../cubits/clinic_cubit.dart';
import '../../../../data/models/specialty_model.dart';

class ClinicRegisterScreen extends StatefulWidget {
  const ClinicRegisterScreen({super.key});

  @override
  State<ClinicRegisterScreen> createState() => _ClinicRegisterScreenState();
}

class _ClinicRegisterScreenState extends State<ClinicRegisterScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _locationDetailsCtrl = TextEditingController();

  String? _selectedSpecialtyId;
  bool _obscurePassword = true;
  final _locations = ['العاصمة','حولي','الفروانية','الأحمدي','الجهراء','مبارك الكبير'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ClinicCubit>().fetchSpecialties());
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _priceCtrl.dispose();
    _aboutCtrl.dispose();
    _locationCtrl.dispose();
    _locationDetailsCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (_phoneCtrl.text.isEmpty || _passwordCtrl.text.isEmpty || _nameCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _locationCtrl.text.isEmpty || _selectedSpecialtyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء تعبئة كافة الحقول المطلوبة', style: TextStyle(fontFamily: 'Cairo'))),
      );
      return;
    }

    final double? price = double.tryParse(_priceCtrl.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال سعر صحيح', style: TextStyle(fontFamily: 'Cairo'))),
      );
      return;
    }

    context.read<AuthCubit>().registerClinic(
      phone: _phoneCtrl.text,
      password: _passwordCtrl.text,
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      price: price,
      specialtyId: int.tryParse(_selectedSpecialtyId ?? ''),
      about: _aboutCtrl.text,
      location: '${_locationCtrl.text} - ${_locationDetailsCtrl.text}',
    );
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
          appBar: AppBar(
            backgroundColor: AppColors.cPrimary,
            elevation: 0,
            leading: AppBackButton(onTap: () => Navigator.pop(context)),
            title: Text('تسجيل عيادة جديدة', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('اسم العيادة *'),
                TextFormField(
                  controller: _nameCtrl,
                  onTapOutside: (event) => FocusScope.of(context).unfocus(),
                  decoration: _inputDecoration('أدخل اسم العيادة'),
                  style: AppTextStyles.body,
                ),

                _buildLabel('رقم جوال العيادة *'),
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
                      onTapOutside: (event) => FocusScope.of(context).unfocus(),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                      decoration: _inputDecoration('2XXXXXXX'),
                      style: AppTextStyles.body.copyWith(fontSize: 18, letterSpacing: 2),
                    ),
                  ),
                ]),

                _buildLabel('البريد الإلكتروني *'),
                _buildTextField(_emailCtrl, 'example@clinic.com', keyboardType: TextInputType.emailAddress),

                _buildLabel('المنطقة *'),
                _buildLocationDropdown(),

                _buildLabel('التخصص *'),
                _buildSpecialtyDropdown(),

                _buildLabel('تفاصيل الموقع (اختياري)'),
                _buildTextField(_locationDetailsCtrl, 'مثال: قطعة 1، شارع 10، مبنى 5'),

                _buildLabel('سعر الكشف (د.ك) *'),
                _buildTextField(_priceCtrl, 'مثال: 10.000', keyboardType: const TextInputType.numberWithOptions(decimal: true)),

                _buildLabel('نبذة عن العيادة'),
                TextFormField(
                  controller: _aboutCtrl,
                  maxLines: 3,
                  onTapOutside: (event) => FocusScope.of(context).unfocus(),
                  decoration: _inputDecoration('اكتب وصفاً مختصراً للعيادة'),
                  style: AppTextStyles.body,
                ),

                _buildLabel('كلمة المرور *'),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  onTapOutside: (event) => FocusScope.of(context).unfocus(),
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
                const SizedBox(height: 32),

                AppButton(label: 'إنشاء حساب العيادة', isLoading: isLoading, onTap: _register, bg: AppColors.cPrimary),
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

  Widget _buildTextField(TextEditingController controller, String hint, {TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onTapOutside: (event) => FocusScope.of(context).unfocus(),
      decoration: _inputDecoration(hint),
      style: AppTextStyles.body,
    );
  }

  Widget _buildLocationDropdown() {
    return DropdownButtonFormField<String>(
      value: _locations.contains(_locationCtrl.text) ? _locationCtrl.text : null,
      decoration: _inputDecoration('اختر المنطقة'),
      items: _locations.map((loc) => DropdownMenuItem(
        value: loc,
        child: Text(loc, style: AppTextStyles.body.copyWith(color: Colors.black87),),
      )).toList(),
      onChanged: (val) {
        if (val != null) _locationCtrl.text = val;
      },
      style: AppTextStyles.body,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.cPrimary),
    );
  }

  Widget _buildSpecialtyDropdown() {
    return BlocBuilder<ClinicCubit, ClinicState>(
      builder: (context, state) {
        final List<SpecialtyModel> specs = (state is ClinicLoaded)
            ? (state.specialties ?? [])
            : [];

        return DropdownButtonFormField<String>(
          value: specs.any((s) => s.id == _selectedSpecialtyId) ? _selectedSpecialtyId : null,
          decoration: _inputDecoration('اختر التخصص'),
          items: specs.map((s) => DropdownMenuItem(
            value: s.id,
            child: Text(s.name, style: AppTextStyles.body.copyWith(color: Colors.black87),),
          )).toList(),
          onChanged: (val) {
            setState(() => _selectedSpecialtyId = val);
          },
          style: AppTextStyles.body,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.cPrimary),
        );
      },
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
