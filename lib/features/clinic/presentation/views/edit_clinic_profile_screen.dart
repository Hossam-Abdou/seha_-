import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../data/models/clinic_model.dart';
import '../../../../data/models/specialty_model.dart';
import '../cubits/clinic_cubit.dart';

// ─────────────────────────────────────────────────────────────────────────────
// EditClinicProfileScreen
// Pre-fills all fields from the current ClinicModel.
// On save → PUT /clinics/:id  via updateClinicProfile()
// ─────────────────────────────────────────────────────────────────────────────
class EditClinicProfileScreen extends StatefulWidget {
  final ClinicModel clinic;
  const EditClinicProfileScreen({super.key, required this.clinic});

  @override
  State<EditClinicProfileScreen> createState() =>
      _EditClinicProfileScreenState();
}

class _EditClinicProfileScreenState extends State<EditClinicProfileScreen> {
  // ── Controllers ──────────────────────────────────────────
  late final TextEditingController _nameCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _aboutCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _locationDetailsCtrl;

  String? _selectedSpecialtyId;
  bool _isAvailable = true;

  final _locations = [
    'السالمية', 'حولي', 'الجابرية', 'الكويت',
    'الفروانية', 'الأحمدي', 'الجهراء', 'مبارك الكبير',
    'الرميثية', 'بيان', 'الرقة', 'الفنطاس',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.clinic;
    _nameCtrl     = TextEditingController(text: c.name);
    
    final locParts = (c.location ?? '').split(' - ');
    _locationCtrl = TextEditingController(text: locParts.isNotEmpty ? locParts[0] : '');
    _locationDetailsCtrl = TextEditingController(text: locParts.length > 1 ? locParts[1] : '');
    
    _aboutCtrl    = TextEditingController(text: c.about ?? '');
    _priceCtrl    = TextEditingController(
        text: c.price != null ? c.price!.toStringAsFixed(3) : '');
    _phoneCtrl    = TextEditingController(text: c.phone);
    _emailCtrl    = TextEditingController(text: c.email ?? '');
    _selectedSpecialtyId = c.specialty?.id;
    _isAvailable  = c.isAvailable ?? true;

    // Fetch specialties
    Future.microtask(() => context.read<ClinicCubit>().fetchSpecialties());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _aboutCtrl.dispose();
    _priceCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _locationDetailsCtrl.dispose();
    super.dispose();
  }

  // ── Save ─────────────────────────────────────────────────
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final clinicId = prefs.getString('user_id');
    if (clinicId == null) return;

    final double? price = _priceCtrl.text.trim().isNotEmpty
        ? double.tryParse(_priceCtrl.text.trim())
        : null;

    context.read<ClinicCubit>().updateClinicProfile(
          clinicId: clinicId,
          name: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : null,
          phone: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
          email: _emailCtrl.text.trim().isNotEmpty ? _emailCtrl.text.trim() : null,
          specialty: _selectedSpecialtyId,
          location: '${_locationCtrl.text.trim()} - ${_locationDetailsCtrl.text.trim()}',
          about: _aboutCtrl.text.trim().isNotEmpty ? _aboutCtrl.text.trim() : null,
          price: price,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClinicCubit, ClinicState>(
      listener: (context, state) {
        if (state is ClinicActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message,
                style: const TextStyle(
                    fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape: const StadiumBorder(),
          ));
          Navigator.pop(context);
        } else if (state is ClinicError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message,
                style: const TextStyle(
                    fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            backgroundColor: AppColors.red,
            behavior: SnackBarBehavior.floating,
            shape: const StadiumBorder(),
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: CustomScrollView(
          slivers: [
            // ── Gradient header ──────────────────────────────
            SliverToBoxAdapter(child: _buildHeader()),

            // ── Form ─────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Basic info card
                  _SectionLabel('المعلومات الأساسية'),
                   AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      _FieldTile(
                        label: 'اسم العيادة',
                        hint: 'مثال: عيادة الشفاء التخصصية',
                        controller: _nameCtrl,
                        icon: Icons.local_hospital_outlined,
                      ),
                      _divider(),
                      _FieldTile(
                        label: 'رقم الهاتف',
                        hint: '90000000',
                        controller: _phoneCtrl,
                        icon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _divider(),
                      _FieldTile(
                        label: 'البريد الإلكتروني',
                        hint: 'clinic@example.com',
                        controller: _emailCtrl,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      _divider(),
                      _SpecialtyTile(
                        selectedId: _selectedSpecialtyId,
                        onChanged: (id) => setState(() => _selectedSpecialtyId = id),
                      ),
                      _divider(),
                      _LocationTile(
                        controller: _locationCtrl,
                        locations: _locations,
                      ),
                      _divider(),
                      _FieldTile(
                        label: 'تفاصيل الموقع (اختياري)',
                        hint: 'مثال: قطعة 1، شارع 10، مبنى 5',
                        controller: _locationDetailsCtrl,
                        icon: Icons.map_outlined,
                      ),
                      _divider(),
                      _FieldTile(
                        label: 'رسوم الحجز (د.ك)',
                        hint: '5.000',
                        controller: _priceCtrl,
                        icon: Icons.payments_outlined,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputAction: TextInputAction.next,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 16),

                  // About card
                  _SectionLabel('نبذة عن العيادة'),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('وصف العيادة',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textHint)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _aboutCtrl,
                            maxLines: 4,
                            textAlign: TextAlign.right,
                            textInputAction: TextInputAction.newline,
                            onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
                            style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                color: AppColors.text,
                                height: 1.6),
                            decoration: InputDecoration(
                              hintText:
                                  'اكتب نبذة مختصرة عن العيادة، تخصصاتها، وما يميزها...',
                              hintStyle: const TextStyle(
                                  fontFamily: 'Cairo',
                                  color: AppColors.textHint,
                                  fontSize: 13),
                              filled: true,
                              fillColor: AppColors.bg,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide:
                                      const BorderSide(color: AppColors.border)),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide:
                                      const BorderSide(color: AppColors.border)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: AppColors.cPrimary, width: 1.5)),
                              contentPadding: const EdgeInsets.all(14),
                            ),
                          ),
                        ]),
                  ),

                  const SizedBox(height: 16),

                  // Availability card
                  // _SectionLabel('الحالة'),
                  // AppCard(
                  //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  //   child: Row(children: [
                  //     Container(
                  //       width: 40,
                  //       height: 40,
                  //       decoration: BoxDecoration(
                  //         color: _isAvailable
                  //             ? AppColors.greenLight
                  //             : AppColors.bg,
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //       child: Icon(
                  //         _isAvailable
                  //             ? Icons.check_circle_outline_rounded
                  //             : Icons.pause_circle_outline_rounded,
                  //         color: _isAvailable
                  //             ? AppColors.green
                  //             : AppColors.textHint,
                  //         size: 22,
                  //       ),
                  //     ),
                  //     const SizedBox(width: 14),
                  //     Expanded(
                  //       child: Column(
                  //           crossAxisAlignment: CrossAxisAlignment.start,
                  //           children: [
                  //             const Text('قبول المواعيد',
                  //                 style: TextStyle(
                  //                     fontFamily: 'Cairo',
                  //                     fontSize: 14,
                  //                     fontWeight: FontWeight.w700,
                  //                     color: AppColors.text)),
                  //             Text(
                  //               _isAvailable
                  //                   ? 'العيادة تقبل حجوزات جديدة'
                  //                   : 'العيادة موقوفة مؤقتاً',
                  //               style: TextStyle(
                  //                   fontFamily: 'Cairo',
                  //                   fontSize: 12,
                  //                   color: _isAvailable
                  //                       ? AppColors.green
                  //                       : AppColors.textHint),
                  //             ),
                  //           ]),
                  //     ),
                  //     // Toggle
                  //     GestureDetector(
                  //       onTap: () =>
                  //           setState(() => _isAvailable = !_isAvailable),
                  //       child: AnimatedContainer(
                  //         duration: const Duration(milliseconds: 220),
                  //         width: 48,
                  //         height: 26,
                  //         decoration: BoxDecoration(
                  //           color: _isAvailable
                  //               ? AppColors.green
                  //               : AppColors.border,
                  //           borderRadius: BorderRadius.circular(13),
                  //         ),
                  //         child: AnimatedAlign(
                  //           duration: const Duration(milliseconds: 220),
                  //           alignment: _isAvailable
                  //               ? Alignment.centerRight
                  //               : Alignment.centerLeft,
                  //           child: Container(
                  //             margin: const EdgeInsets.all(3),
                  //             width: 20,
                  //             height: 20,
                  //             decoration: const BoxDecoration(
                  //                 color: Colors.white, shape: BoxShape.circle),
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ]),
                  // ),

                  const SizedBox(height: 28),

                  // Save button
                  BlocBuilder<ClinicCubit, ClinicState>(
                    builder: (context, state) {
                      final loading = state is ClinicLoading;
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: loading ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cPrimary,
                            disabledBackgroundColor:
                                AppColors.cPrimary.withOpacity(0.4),
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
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
                              : const Text('حفظ التغييرات',
                                  style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                        ),
                      );
                    },
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cPrimary, AppColors.cAccent],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 28,
        left: 20,
        right: 20,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          GhostBackButton(onTap: () => Navigator.pop(context)),
          // const Spacer(),
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          //   decoration: BoxDecoration(
          //     color: Colors.white.withOpacity(0.18),
          //     borderRadius: BorderRadius.circular(20),
          //     border: Border.all(color: Colors.white.withOpacity(0.3)),
          //   ),
          //   child: Row(children: [
          //     const Icon(Icons.edit_outlined, color: Colors.white, size: 14),
          //     const SizedBox(width: 6),
          //     const Text('تعديل الملف',
          //         style: TextStyle(
          //             fontFamily: 'Cairo',
          //             fontSize: 12,
          //             color: Colors.white,
          //             fontWeight: FontWeight.w600)),
          //   ]),
          // ),
        ]),
        const SizedBox(height: 20),
        // Avatar + name
        Row(children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: Colors.white.withOpacity(0.4), width: 2),
            ),
            child: const Center(
              child: Icon(Icons.local_hospital_rounded,
                  color: Colors.white, size: 30),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                widget.clinic.name,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                widget.clinic.specialty?.name ?? 'عيادة',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.75)),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    widget.clinic.isAvailable == true
                        ? Icons.check_circle_rounded
                        : Icons.pause_circle_rounded,
                    color: Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    widget.clinic.isAvailable == true
                        ? 'تقبل حجوزات'
                        : 'موقوفة',
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _divider() =>
      const Divider(height: 1, thickness: 1, color: Color(0x0A000000));
}

// ── Specialty selection tile ─────────────────────────────
class _SpecialtyTile extends StatelessWidget {
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  const _SpecialtyTile({required this.selectedId, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClinicCubit, ClinicState>(
      builder: (context, state) {
        final List<SpecialtyModel> specs = (state is ClinicLoaded)
            ? (state.specialties ?? [])
            : [];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.category_outlined,
                  size: 20, color: AppColors.cPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('التخصص الرئيسي',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textHint)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: specs.any((s) => s.id == selectedId) ? selectedId : null,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              color: AppColors.cPrimary),
                          hint: const Text('اختر التخصص',
                              style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  color: AppColors.text)),
                          style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: AppColors.text),
                          items: specs
                              .map((s) => DropdownMenuItem(
                                    value: s.id,
                                    child: Text(s.name, textAlign: TextAlign.right),
                                  ))
                              .toList(),
                          onChanged: onChanged,
                        ),
                      ),
                    ),
                  ]),
            ),
          ]),
        );
      },
    );
  }
}

// ── Section label ─────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4, top: 2),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textHint,
            letterSpacing: 0.6),
      ),
    );
  }
}

// ── Generic field tile inside a card ─────────────────────
class _FieldTile extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? inputAction;

  const _FieldTile({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.keyboardType,
    this.inputAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.cPrimary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint)),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              keyboardType: keyboardType ?? TextInputType.text,
              textInputAction: inputAction ?? TextInputAction.next,
              textAlign: TextAlign.right,
              onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
              style: const TextStyle(
                  fontFamily: 'Cairo', fontSize: 15, color: AppColors.text),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontFamily: 'Cairo',
                    color: AppColors.textHint,
                    fontSize: 14),
                filled: true,
                fillColor: AppColors.bg,
                isDense: true,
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
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ── Location dropdown tile ────────────────────────────────
class _LocationTile extends StatefulWidget {
  final TextEditingController controller;
  final List<String> locations;
  const _LocationTile({required this.controller, required this.locations});

  @override
  State<_LocationTile> createState() => _LocationTileState();
}

class _LocationTileState extends State<_LocationTile> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.locations.contains(widget.controller.text)
        ? widget.controller.text
        : null;
    if (_selected == null && widget.controller.text.isNotEmpty) {
      // Custom location not in list — keep it as free text
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.location_on_outlined,
              size: 20, color: AppColors.cPrimary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('المنطقة',
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selected,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.cPrimary),
                  hint: Text(
                    widget.controller.text.isNotEmpty
                        ? widget.controller.text
                        : 'اختر المنطقة',
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        color: AppColors.text),
                  ),
                  style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      color: AppColors.text),
                  items: widget.locations
                      .map((loc) => DropdownMenuItem(
                            value: loc,
                            child: Text(loc, textAlign: TextAlign.right),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selected = val);
                    if (val != null) widget.controller.text = val;
                  },
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
