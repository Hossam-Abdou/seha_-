import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubits/clinic_cubit.dart';

class AddMedicalRecordScreen extends StatefulWidget {
  final String patientId;
  final String patientName;
  final String? appointmentId;

  const AddMedicalRecordScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    this.appointmentId,
  });

  @override
  State<AddMedicalRecordScreen> createState() => _AddMedicalRecordScreenState();
}

class _AddMedicalRecordScreenState extends State<AddMedicalRecordScreen> {
  // ── Controllers ──────────────────────────────────────────
  final _diagnosisCtrl  = TextEditingController();
  final _procedureCtrl  = TextEditingController();
  final _notesCtrl      = TextEditingController();
  final _feeCtrl        = TextEditingController();
  final _medicineCtrl   = TextEditingController();

  // ── State ────────────────────────────────────────────────
  String _visitType = 'كشف';
  String? _followUp;
  final List<String> _medicines = [];

  static const _visitTypes = ['كشف', 'متابعة', 'إجراء', 'طوارئ'];

  static const _followUps = [
    'بعد أسبوع',
    'بعد أسبوعين',
    'بعد شهر',
    'بعد 3 أشهر',
    'بعد 6 أشهر',
    'لا يوجد',
  ];

  @override
  void dispose() {
    _diagnosisCtrl.dispose();
    _procedureCtrl.dispose();
    _notesCtrl.dispose();
    _feeCtrl.dispose();
    _medicineCtrl.dispose();
    super.dispose();
  }

  // ── Add medicine chip ────────────────────────────────────
  void _addMedicine() {
    final val = _medicineCtrl.text.trim();
    if (val.isEmpty) return;
    setState(() {
      _medicines.add(val);
      _medicineCtrl.clear();
    });
  }

  // ── Submit ───────────────────────────────────────────────
  Future<void> _submit() async {
    final diagnosis = _diagnosisCtrl.text.trim();
    if (diagnosis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('يرجى إدخال التشخيص أولاً', style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AppColors.red,
      ));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id') ?? '';

    if (!mounted) return;
    context.read<ClinicCubit>().addMedicalRecord(
      patientId:     widget.patientId,
      clinicId:      clinicId,
      appointmentId: widget.appointmentId,
      diagnosis:     diagnosis,
      procedure:     _procedureCtrl.text.trim(),
      medicines:     _medicines.join('، '),
      notes:         _notesCtrl.text.trim(),
      visitType:     _visitType,
      followUp:      _followUp ?? '',
      fee:           double.tryParse(_feeCtrl.text.trim()) ?? 0,
      date:          DateTime.now().toIso8601String().split('T')[0],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<ClinicCubit, ClinicState>(
        listener: (context, state) {
          if (state is ClinicActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.green,
            ));
            Navigator.pop(context, true); // return true so parent can refresh
          } else if (state is ClinicError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo')),
              backgroundColor: AppColors.red,
            ));
          }
        },
        builder: (context, state) {
          final isLoading = state is ClinicLoading;

          return CustomScrollView(
            slivers: [
              // ── Hero header ──────────────────────────────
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
                    right: 20,
                    left: 20,
                    bottom: 28,
                  ),
                  child: Column(children: [
                    Row(children: [
                      GhostBackButton(onTap: () => Navigator.pop(context)),
                      const SizedBox(width: 10),
                      const Text('إضافة سجل طبي',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.white70)),
                    ]),
                    const SizedBox(height: 18),
                    // Patient chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.25)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.person_rounded, color: Colors.white70, size: 18),
                        const SizedBox(width: 10),
                        Text(widget.patientName,
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                        const Spacer(),
                        const Icon(Icons.medical_services_rounded, color: Colors.white70, size: 16),
                      ]),
                    ),
                  ]),
                ),
              ),

              // ── Form card ────────────────────────────────
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        // ── Visit type ───────────────────
                        _SectionLabel('نوع الزيارة'),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _visitTypes.map((type) {
                              final isSelected = type == _visitType;
                              final color = switch (type) {
                                'كشف'    => AppColors.cPrimary,
                                'متابعة' => AppColors.green,
                                'إجراء'  => AppColors.amber,
                                'طوارئ'  => AppColors.red,
                                _        => AppColors.cPrimary,
                              };
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: GestureDetector(
                                  onTap: () => setState(() => _visitType = type),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: isSelected ? color : Colors.white,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(color: isSelected ? color : AppColors.border, width: 1.5),
                                    ),
                                    child: Text(type,
                                        style: TextStyle(
                                          fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
                                          color: isSelected ? Colors.white : AppColors.textSub,
                                        )),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 16),

                        // ── Diagnosis ────────────────────
                        _SectionLabel('🎯 التشخيص', required: true),
                        const SizedBox(height: 8),
                        _TextArea(
                          controller: _diagnosisCtrl,
                          hint: 'اكتب التشخيص هنا...',
                          minLines: 2,
                          maxLines: 4,
                        ),

                        const SizedBox(height: 16),

                        // ── Procedure ────────────────────
                        _SectionLabel('⚕️ الإجراء المُنفَّذ'),
                        const SizedBox(height: 8),
                        _TextArea(
                          controller: _procedureCtrl,
                          hint: 'مثال: حشو ضرسي + تنظيف الأسنان',
                          minLines: 1,
                          maxLines: 3,
                        ),

                        const SizedBox(height: 16),

                        // ── Medicines ────────────────────
                        _SectionLabel('💊 الأدوية الموصوفة'),
                        const SizedBox(height: 8),
                        // Chips
                        if (_medicines.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _medicines.asMap().entries.map((entry) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.cLight,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(entry.value,
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.cPrimary)),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => setState(() => _medicines.removeAt(entry.key)),
                                    child: const Icon(Icons.close_rounded, size: 14, color: AppColors.cPrimary),
                                  ),
                                ]),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                        ],
                        // Input row
                        Row(children: [
                          Expanded(
                            child: TextField(
                              controller: _medicineCtrl,
                              onSubmitted: (_) => _addMedicine(),
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'مثال: أموكسيسيلين 500mg',
                                hintStyle: const TextStyle(fontFamily: 'Cairo', color: AppColors.textHint, fontSize: 13),
                                filled: true,
                                fillColor: AppColors.bg,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.cPrimary, width: 1.5),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _addMedicine,
                            child: Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(color: AppColors.cLight, borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.add_rounded, color: AppColors.cPrimary),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        const Text('اضغط Enter أو + لإضافة دواء',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),

                        const SizedBox(height: 16),

                        // ── Notes ────────────────────────
                        _SectionLabel('📝 ملاحظات للمريض'),
                        const SizedBox(height: 8),
                        _TextArea(
                          controller: _notesCtrl,
                          hint: 'تعليمات، توصيات، تحذيرات...',
                          minLines: 2,
                          maxLines: 4,
                        ),

                        const SizedBox(height: 16),

                        // ── Fee ──────────────────────────
                        _SectionLabel('💰 رسوم الزيارة (د.ك)'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _feeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.cPrimary),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0.000',
                            hintStyle: const TextStyle(fontFamily: 'Cairo', color: AppColors.textHint),
                            filled: true,
                            fillColor: AppColors.bg,
                            suffixText: 'د.ك',
                            suffixStyle: const TextStyle(fontFamily: 'Cairo', color: AppColors.textSub, fontSize: 13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.cPrimary, width: 1.5),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                          ),
                        ),

                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 16),

                        // ── Follow-up ────────────────────
                        _SectionLabel('📅 موعد المتابعة'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _followUps.map((fu) {
                            final isSelected = fu == _followUp;
                            return GestureDetector(
                              onTap: () => setState(() => _followUp = isSelected ? null : fu),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.cPrimary : Colors.white,
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: isSelected ? AppColors.cPrimary : AppColors.border,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(fu,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? Colors.white : AppColors.textSub,
                                    )),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 28),

                        // ── Submit ────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.cPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                              elevation: 0,
                            ),
                            child: isLoading
                                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : const Text('💾 حفظ السجل الطبي',
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('إلغاء',
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.textSub)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool required;
  const _SectionLabel(this.text, {this.required = false});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      if (required)
        const Text(' *', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w800, fontSize: 14)),
      Text(text,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
    ]);
  }
}

class _TextArea extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines, maxLines;
  const _TextArea({required this.controller, required this.hint, required this.minLines, required this.maxLines});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.text),
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Cairo', color: AppColors.textHint, fontSize: 13),
        filled: true,
        fillColor: AppColors.bg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.cPrimary, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}