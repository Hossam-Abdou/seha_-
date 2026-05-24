import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/notification_service.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

import '../cubits/patient_cubit.dart';

// ═══════════════════════════════════════════════════════════════════
// SEARCH SCREEN  (tab in bottom nav)
// ═══════════════════════════════════════════════════════════════════

class PatientSearchScreen extends StatefulWidget {
  const PatientSearchScreen({super.key});
  @override
  State<PatientSearchScreen> createState() => _PatientSearchScreenState();
}

class _PatientSearchScreenState extends State<PatientSearchScreen> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  // All 12 specialties mapped to their real icon assets
  static const _specs = [
    (Assets.iconsDentalDentistry,    'أسنان'),
    (Assets.iconsEyesOphthalmology,  'عيون'),
    (Assets.iconsHeartCardiology,    'قلب'),
    (Assets.iconsBonesOrthopedics,   'عظام'),
    (Assets.iconsBrainNeurology,     'أعصاب'),
    (Assets.iconsPediatricsChildren, 'أطفال'),
    (Assets.iconsGeneralMedicine,    'عام'),
    (Assets.iconsLungsRespiratory,   'تنفسية'),
    (Assets.iconsDermatologySkin,    'جلدية'),
    (Assets.iconsEntEarNoseThroat, 'أذن وأنف'),
    (Assets.iconsLaboratoryTests,    'مختبرات'),
    (Assets.iconsInternalMedicine,   'داخلية'),
  ];


  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() => _hasText = _ctrl.text.isNotEmpty));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [

        // ── Header + search bar ──────────────────────────
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.white,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('البحث', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: Row(children: [
                    Image.asset(Assets.iconsPatientNavSearch, width: 18, height: 18),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن عيادة أو تخصص أو طبيب...',
                        hintStyle: AppTextStyles.bodySm,
                        border: InputBorder.none, isDense: true,
                        contentPadding: EdgeInsets.zero, filled: false,
                      ),
                      style: AppTextStyles.body,
                    )),
                    if (_hasText)
                      GestureDetector(onTap: () => _ctrl.clear(), child: const Icon(Icons.close, size: 16, color: AppColors.textHint)),
                  ]),
                )),
                const SizedBox(width: 10),
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(12)),
                  child: Center(
                    child: Image.asset(Assets.iconsStatsChart, width: 20, height: 20),
                  ),
                ),
              ]),
            ]),
          ),
        ),

        // ── Specialties grid (4×3) ────────────────────────
        SliverToBoxAdapter(child: SectionRow(title: 'التخصصات')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
                  (_, i) {
                final (iconPath, name) = _specs[i];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(context, Routes.specialtyScreen, arguments: name),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Image.asset(iconPath, width: 26, height: 26),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            name,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textSub,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
              childCount: _specs.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, childAspectRatio: 0.85, crossAxisSpacing: 10, mainAxisSpacing: 10,
            ),
          ),
        ),
      ]),
    );
  }
}


// ═══════════════════════════════════════════════════════════════════
// NOTIFICATIONS SCREEN  (live — reads from Supabase)
// [Routes.patientNotifications]
// ═══════════════════════════════════════════════════════════════════

class PatientNotificationsScreen extends StatefulWidget {
  const PatientNotificationsScreen({super.key});
  @override
  State<PatientNotificationsScreen> createState() =>
      _PatientNotificationsScreenState();
}

class _PatientNotificationsScreenState
    extends State<PatientNotificationsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await NotificationService.instance.fetchAll();
      if (mounted) setState(() { _items = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'تعذّر تحميل الإشعارات'; _loading = false; });
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.instance.markAllRead();
    await _load();
  }

  // ── Pick icon & colour based on notification type ─────────
  (String, Color) _iconFor(String? type) {
    switch (type) {
      case 'appointment': return (Assets.iconsPatientNavAppointments, AppColors.cLight);
      case 'reminder':    return (Assets.iconsTimeClock,              AppColors.amberLight);
      case 'payment':     return (Assets.iconsPriceMoney,             AppColors.greenLight);
      case 'promo':       return (Assets.iconsPremiumDiamond,         AppColors.pLight);
      case 'cancelled':   return (Assets.iconsBusyUnavailable,        AppColors.redLight);
      default:            return (Assets.iconsNotificationBell,       AppColors.pLight);
    }
  }

  String _timeAgo(String? iso) {
    if (iso == null) return '';
    try {
      final dt  = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60)  return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours  < 24)  return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays   < 7)   return 'منذ ${diff.inDays} يوم';
      return 'منذ ${(diff.inDays / 7).floor()} أسبوع';
    } catch (_) { return ''; }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => n['is_read'] == false).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text('الإشعارات', style: AppTextStyles.h4),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text('تحديد الكل مقروء',
                  style: AppTextStyles.label.copyWith(color: AppColors.pPrimary)),
            ),
        ],
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.border)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.pPrimary))
          : _error != null
          ? Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_error!, style: AppTextStyles.body),
            const SizedBox(height: 12),
            TextButton(onPressed: _load, child: const Text('إعادة المحاولة')),
          ]))
          : _items.isEmpty
          ? Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🔔', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('لا توجد إشعارات', style: AppTextStyles.body.copyWith(color: AppColors.textSub)),
          ]))
          : RefreshIndicator(
        onRefresh: _load,
        color: AppColors.pPrimary,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _items.length,
          separatorBuilder: (_, __) =>
          const Divider(height: 1, color: AppColors.border),
          itemBuilder: (_, i) {
            final n       = _items[i];
            final isUnread = n['is_read'] == false;
            final (iconPath, iconBg) = _iconFor(n['type']?.toString());
            return GestureDetector(
              onTap: () async {
                if (isUnread) {
                  await NotificationService.instance
                      .markRead(n['id'].toString());
                  setState(() => _items[i]['is_read'] = true);
                }
              },
              child: Container(
                color: isUnread
                    ? AppColors.pLight.withOpacity(0.4)
                    : Colors.transparent,
                padding: const EdgeInsets.all(16),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(14)),
                        child: Center(
                            child: Image.asset(iconPath,
                                width: 20, height: 20)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(n['title']?.toString() ?? '',
                                    style: AppTextStyles.bodyMd),
                                const SizedBox(height: 4),
                                Text(n['body']?.toString() ?? '',
                                    style: AppTextStyles.bodySm
                                        .copyWith(height: 1.5)),
                                const SizedBox(height: 6),
                                Text(
                                  _timeAgo(n['created_at']?.toString()),
                                  style: AppTextStyles.label.copyWith(
                                      color: isUnread
                                          ? AppColors.pPrimary
                                          : AppColors.textHint),
                                ),
                              ])),
                      if (isUnread)
                        Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: const BoxDecoration(
                                color: AppColors.pPrimary,
                                shape: BoxShape.circle)),
                    ]),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PATIENT SETTINGS SCREEN
// [Routes.patientSettings]
// ═══════════════════════════════════════════════════════════════════

class PatientSettingsScreen extends StatelessWidget {
  const PatientSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text('الإعدادات', style: AppTextStyles.h4),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _Section(title: 'الحساب', children: [
          SettingsItem(iconBg: AppColors.pLight,   iconAsset: Assets.iconsPatientPerson,  label: 'تعديل الملف الشخصي', onTap: () => Navigator.pushNamed(context, Routes.patientProfileEdit)),
          const Divider(height: 1, color: AppColors.border),
          SettingsItem(iconBg: AppColors.cLight,   iconAsset: Assets.iconsPaymentCard,    label: 'طرق الدفع', value: 'KNET ✓'),
          const Divider(height: 1, color: AppColors.border),
          SettingsItem(iconBg: const Color(0xFFE7F8EE), iconAsset: Assets.iconsMedicalRecords, label: 'السجلات الطبية', onTap: () => Navigator.pushNamed(context, Routes.medicalRecords)),
        ]),
        const SizedBox(height: 14),
        _Section(title: 'الإشعارات', children: [
          SettingsItem(iconBg: AppColors.amberLight, iconAsset: Assets.iconsNotificationBell, label: 'إشعارات المواعيد', trailing: _Toggle(true)),
          const Divider(height: 1, color: AppColors.border),
          SettingsItem(iconBg: AppColors.amberLight, iconAsset: Assets.iconsNumberCode,       label: 'إشعارات SMS', trailing: _Toggle(false)),
        ]),
        const SizedBox(height: 14),
        _Section(title: 'التطبيق', children: [
          SettingsItem(iconBg: AppColors.pLight, iconAsset: Assets.iconsLanguageGlobe, label: 'اللغة', value: 'العربية'),
          const Divider(height: 1, color: AppColors.border),
          SettingsItem(iconBg: AppColors.pLight, iconAsset: Assets.iconsSecurityLock,  label: 'الأمان والخصوصية'),
          const Divider(height: 1, color: AppColors.border),
          SettingsItem(iconBg: AppColors.greenLight, iconAsset: Assets.iconsMessagesChat, label: 'تواصل معنا'),
        ]),
        AppButton(
          label: '🚪 تسجيل الخروج',
          bg: AppColors.redLight,
          textColor: AppColors.red,
          onTap: () {
            context.read<PatientCubit>().logout();
            Navigator.pushNamedAndRemoveUntil(context, Routes.userType, (route) => false);
          },
        ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 8, right: 4, left: 4),
        child: Text(title.toUpperCase(), style: AppTextStyles.label.copyWith(fontSize: 11)),
      ),
      AppCard(padding: EdgeInsets.zero, child: Column(children: children)),
    ]);
  }
}

class _Toggle extends StatefulWidget {
  final bool initial;
  const _Toggle(this.initial);
  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  late bool _on;
  @override
  void initState() { super.initState(); _on = widget.initial; }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _on = !_on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44, height: 24,
        decoration: BoxDecoration(
          color: _on ? AppColors.pPrimary : AppColors.border,
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: _on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3), width: 18, height: 18,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// MEDICAL RECORDS SCREEN
// [Routes.medicalRecords]
// ═══════════════════════════════════════════════════════════════════


// class MedicalRecordsScreen extends StatelessWidget {
//   const MedicalRecordsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bg,
//       body: CustomScrollView(slivers: [
//         SliverToBoxAdapter(
//           child: Container(
//             decoration: const BoxDecoration(gradient: AppColors.patientGradient),
//             padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 26),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Row(children: [
//                 GhostBackButton(onTap: () => Navigator.pop(context)),
//                 const SizedBox(width: 12),
//                 Text('السجلات الطبية', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
//               ]),
//               const SizedBox(height: 18),
//               Container(
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(color: Colors.white.withOpacity(0.25)),
//                 ),
//                 child: Row(children: [
//                   _HealthStat('فصيلة الدم', 'O+'),
//                   Container(width: 1, height: 36, color: Colors.white.withOpacity(0.3)),
//                   _HealthStat('العمر', '35 سنة'),
//                   Container(width: 1, height: 36, color: Colors.white.withOpacity(0.3)),
//                   _HealthStat('الحساسية', 'لا يوجد'),
//                 ]),
//               ),
//             ]),
//           ),
//         ),
//
//         SliverPadding(
//           padding: const EdgeInsets.all(20),
//           sliver: SliverList(delegate: SliverChildListDelegate([
//             AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Text('المعلومات الصحية', style: AppTextStyles.label),
//               const SizedBox(height: 14),
//               InfoRow(icon: Icons.bloodtype_rounded,      iconBg: AppColors.redLight,  label: 'فصيلة الدم',      value: 'O+'),
//               InfoRow(icon: Icons.warning_amber_rounded,  iconBg: AppColors.amberLight, label: 'الحساسية',        value: 'لا يوجد'),
//               InfoRow(icon: Icons.monitor_heart_rounded,  iconBg: AppColors.pLight,    label: 'أمراض مزمنة',     value: 'لا يوجد'),
//               InfoRow(icon: Icons.medication_rounded,     iconBg: AppColors.greenLight, label: 'الأدوية الدائمة', value: 'لا يوجد', isLast: true),
//             ])),
//             const SizedBox(height: 14),
//             AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Row(children: [
//                 Text('زيارات سابقة', style: AppTextStyles.label),
//                 const Spacer(),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
//                   decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(AppRadius.full)),
//                   child: Text('3 زيارات', style: AppTextStyles.label.copyWith(color: AppColors.pPrimary, fontSize: 11)),
//                 ),
//               ]),
//               const SizedBox(height: 14),
//               ...[
//                 (Assets.iconsDentalDentistry,    'عيادة الشفاء', 'مارس 2026',     'أسنان'),
//                 (Assets.iconsHeartCardiology,    'مركز الخليج',  'يناير 2026',    'قلب'),
//                 (Assets.iconsEyesOphthalmology,  'عيادة النور',  'نوفمبر 2025',   'عيون'),
//               ].map((r) => Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Row(children: [
//                   Container(
//                     width: 36, height: 36,
//                     decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(10)),
//                     child: Center(
//                       child: Image.asset(r.$1, width: 18, height: 18),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                     Text(r.$2, style: AppTextStyles.bodyMd),
//                     Text('${r.$3} • ${r.$4}', style: AppTextStyles.caption),
//                   ]),
//                   const Spacer(),
//                   const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
//                 ]),
//               )),
//             ])),
//           ])),
//         ),
//       ]),
//     );
//   }
// }


// ═══════════════════════════════════════════════════════════════════
// PATIENT PROFILE EDIT SCREEN
// [Routes.patientProfileEdit]
// ═══════════════════════════════════════════════════════════════════

class PatientProfileEditScreen extends StatefulWidget {
  const PatientProfileEditScreen({super.key});

  @override
  State<PatientProfileEditScreen> createState() => _PatientProfileEditScreenState();
}

class _PatientProfileEditScreenState extends State<PatientProfileEditScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();
  final _bloodTypeCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();

  String? _patientId;

  @override
  void initState() {
    super.initState();
    final state = context.read<PatientCubit>().state;
    if (state is PatientLoaded && state.profile != null) {
      final p = state.profile!;
      _patientId = p.id;
      _nameCtrl.text = p.name;
      _phoneCtrl.text = p.phone;
      _birthDateCtrl.text = p.birthDate ?? '';
      _bloodTypeCtrl.text = p.bloodType ?? '';
      _allergiesCtrl.text = p.allergies ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _birthDateCtrl.dispose();
    _bloodTypeCtrl.dispose();
    _allergiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_patientId == null) return;

    await context.read<PatientCubit>().updateProfile(
      patientId: _patientId!,
      name: _nameCtrl.text,
      birthDate: _birthDateCtrl.text,
      bloodType: _bloodTypeCtrl.text,
      allergies: _allergiesCtrl.text,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الملف الشخصي بنجاح', style: TextStyle(fontFamily: 'Cairo'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.patientGradient),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 26),
            child: Column(children: [
              Row(children: [
                GhostBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('تعديل الملف الشخصي', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text('حدّث بياناتك الشخصية والصحية', style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70)),
                ]),
              ]),
              const SizedBox(height: 18),
              Stack(children: [
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                  ),
                  child: Center(
                    child: Image.asset(Assets.iconsPatientPerson, width: 40, height: 40),
                  ),
                ),
                Positioned(
                  bottom: 0, left: 0,
                  child: Container(
                    width: 28, height: 28,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Center(child: Icon(Icons.edit_rounded, size: 14, color: AppColors.pPrimary)),
                  ),
                ),
              ]),
            ]),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // ── Personal info card ──────────────────────────
            AppCard(
              padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text('المعلومات الشخصية', style: AppTextStyles.label.copyWith(fontSize: 11)),
                ),
                _buildField('الاسم الكامل', _nameCtrl),
                _buildField('رقم الجوال', _phoneCtrl, enabled: false),
                _buildDateField('تاريخ الميلاد', _birthDateCtrl),
              ]),
            ),
            const SizedBox(height: 14),
            // ── Health info card ────────────────────────────
            AppCard(
              padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text('المعلومات الصحية', style: AppTextStyles.label.copyWith(fontSize: 11)),
                ),
                _buildBloodTypeDropdown(),
                // Allergies — multi-line so long text fits
                _buildField('الحساسية (مثال: بنسلين، غبار...)', _allergiesCtrl, maxLines: 3),
              ]),
            ),
            const SizedBox(height: 20),
            AppButton(label: '💾 حفظ التغييرات', onTap: _save),
            const SizedBox(height: 32),
          ])),
        ),
      ]),
    );
  }

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  Widget _buildField(String label, TextEditingController ctrl, {bool enabled = true, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          enabled: enabled,
          textAlign: TextAlign.right,
          maxLines: maxLines,
          style: AppTextStyles.body.copyWith(fontSize: 15, color: enabled ? AppColors.text : AppColors.textHint),
          decoration: InputDecoration(
            hintText: label,
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.textHint),
            filled: true,
            fillColor: enabled ? AppColors.bg : AppColors.bg.withOpacity(0.5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.pPrimary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ]),
    );
  }

  Widget _buildDateField(String label, TextEditingController ctrl) {
    return InkWell(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(ctrl.text) ?? DateTime.now().subtract(const Duration(days: 365 * 20)),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(primary: AppColors.pPrimary),
                textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(textStyle: const TextStyle(fontFamily: 'Cairo'))),
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          ctrl.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
          setState(() {});
        }
      },
      child: _buildField(label, ctrl, enabled: false),
    );
  }

  Widget _buildBloodTypeDropdown() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('فصيلة الدم', style: AppTextStyles.caption),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _bloodTypes.contains(_bloodTypeCtrl.text) ? _bloodTypeCtrl.text : null,
          hint: Text('اختر فصيلة الدم', style: AppTextStyles.body.copyWith(color: AppColors.textHint)),
          items: _bloodTypes.map((b) => DropdownMenuItem(value: b, child: Text(b, style: AppTextStyles.body))).toList(),
          onChanged: (val) => setState(() => _bloodTypeCtrl.text = val!),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.pPrimary, width: 2),
            ),
          ),
          icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.pPrimary),
          dropdownColor: AppColors.white,
          isExpanded: true,
        ),
        const SizedBox(height: 10),
      ]),
    );
  }
}