import 'package:flutter/material.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

// ═══════════════════════════════════════════════════════════════════
// PATIENTS LIST
// ═══════════════════════════════════════════════════════════════════

class ClinicPatientsScreen extends StatefulWidget {
  const ClinicPatientsScreen({super.key});
  @override
  State<ClinicPatientsScreen> createState() => _ClinicPatientsScreenState();
}

class _ClinicPatientsScreenState extends State<ClinicPatientsScreen> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  static const _patients = [
    _Pat('أحمد الكندري',   '+965 9123 4567', '3 زيارات',  'مارس 2026',    'O+',  'p-001'),
    _Pat('فاطمة العنزي',  '+965 9876 5432', '1 زيارة',   'أبريل 2026',   'A+',  'p-002'),
    _Pat('محمد الشمري',   '+965 5555 1234', '5 زيارات',  'فبراير 2026',  'B+',  'p-003'),
    _Pat('نوف المطيري',   '+965 6666 9999', '2 زيارات',  'يناير 2026',   'AB-', 'p-004'),
    _Pat('خالد البدر',    '+965 7777 8888', '7 زيارات',  'ديسمبر 2025',  'O-',  'p-005'),
    _Pat('سارة العجمي',   '+965 4444 3333', '4 زيارات',  'نوفمبر 2025',  'A-',  'p-006'),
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
      body: Column(children: [
        // ── Blue header ──────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [AppColors.cPrimary, AppColors.cAccent],
            ),
          ),
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('المرضى', style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text('جميع مرضى العيادة (${_patients.length})', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withOpacity(0.75))),
            const SizedBox(height: 14),
            // Search
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(AppRadius.full), border: Border.all(color: Colors.white.withOpacity(0.3))),
              child: Row(children: [
                Image.asset(Assets.iconsPatientNavSearch, width: 16, height: 16),
                const SizedBox(width: 8),
                Expanded(child: TextField(
                  controller: _ctrl,
                  style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن مريض...', hintStyle: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.5), fontSize: 14),
                    border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero, filled: false,
                  ),
                )),
                if (_hasText) GestureDetector(onTap: () => _ctrl.clear(), child: Icon(Icons.close, size: 16, color: Colors.white.withOpacity(0.7))),
              ]),
            ),
          ]),
        ),

        // ── Patient list ─────────────────────────────────
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _patients.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final p = _patients[i];
              return AppCard(
                onTap: () => Navigator.pushNamed(context, Routes.clinicPatientDetail, arguments: p.id),
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: AppColors.cLight, shape: BoxShape.circle),
                    child: Center(
                      child: Image.asset(Assets.iconsPatientPerson, width: 26, height: 26),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: AppTextStyles.bodyMd),
                    const SizedBox(height: 2),
                    Text('${p.visits} • ${p.lastVisit}', style: AppTextStyles.caption),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.redLight, borderRadius: BorderRadius.circular(8)),
                    child: Text(p.bloodType, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.red)),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _Pat {
  final String name, phone, visits, lastVisit, bloodType, id;
  const _Pat(this.name, this.phone, this.visits, this.lastVisit, this.bloodType, this.id);
}

// ═══════════════════════════════════════════════════════════════════
// PATIENT DETAIL  [Routes.clinicPatientDetail]
// ═══════════════════════════════════════════════════════════════════

class ClinicPatientDetailScreen extends StatefulWidget {
  final String patientId;
  final ApptStatus initialStatus;
  const ClinicPatientDetailScreen({super.key, required this.patientId, this.initialStatus = ApptStatus.pending});

  @override
  State<ClinicPatientDetailScreen> createState() => _ClinicPatientDetailScreenState();
}

class _ClinicPatientDetailScreenState extends State<ClinicPatientDetailScreen> {
  late ApptStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
  }

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = switch (_status) {
      ApptStatus.pending   => ('بانتظار التأكيد', AppColors.amber),
      ApptStatus.confirmed => ('مؤكد', AppColors.cPrimary),
      ApptStatus.waiting   => ('بالعيادة الآن', const Color(0xFF7C3AED)),
      ApptStatus.done      => ('تم بنجاح', AppColors.green),
      ApptStatus.cancelled => ('ملغي', AppColors.red),
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [

            // ── Blue hero ────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.cPrimary, AppColors.cAccent]),
                ),
                padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, right: 20, left: 20, bottom: 24),
                child: Column(children: [
                  Row(children: [
                    GhostBackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 10),
                    Text('تفاصيل المريض', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.white.withOpacity(0.8))),
                    const Spacer(),
                    PopupMenuButton<ApptStatus>(
                      initialValue: _status,
                      offset: const Offset(0, 40),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 8,
                      onSelected: (ApptStatus newStatus) {
                        setState(() {
                          _status = newStatus;
                        });
                      },
                      itemBuilder: (BuildContext context) {
                        return ApptStatus.values.map((ApptStatus status) {
                          final (sLabel, sColor) = switch (status) {
                            ApptStatus.pending   => ('بانتظار التأكيد', AppColors.amber),
                            ApptStatus.confirmed => ('مؤكد', AppColors.cPrimary),
                            ApptStatus.waiting   => ('بالعيادة الآن', const Color(0xFF7C3AED)),
                            ApptStatus.done      => ('تم بنجاح', AppColors.green),
                            ApptStatus.cancelled => ('ملغي', AppColors.red),
                          };
                          return PopupMenuItem<ApptStatus>(
                            value: status,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(child: Text(sLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: status == _status ? sColor : AppColors.pPrimary), textAlign: TextAlign.right)),
                                const SizedBox(width: 8),
                                Icon(Icons.circle, color: sColor, size: 12),
                              ],
                            ),
                          );
                        }).toList();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(50), border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5)),
                        child: Row(
                          children: [
                            const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 6),
                            Text(statusLabel, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  Row(children: [
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)),
                      child: Center(
                        child: Image.asset(Assets.iconsPatientPerson, width: 30, height: 30),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                      Text('أحمد الكندري', style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('+965 9123 4567', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white70)),
                    ]),
                    const Spacer(),
                    Row(children: [
                      _ContactBtn(Assets.iconsPhoneCall,    AppColors.cLight,    AppColors.cPrimary),
                      const SizedBox(width: 8),
                      _ContactBtn(Assets.iconsMessagesChat, const Color(0xFFE7F8EE), AppColors.green),
                    ]),
                  ]),
                ]),
              ),
            ),

            // ── Appointment details ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('تفاصيل الموعد', style: AppTextStyles.label),
                  const SizedBox(height: 14),
                  InfoRow(icon: Icons.calendar_today_rounded, iconBg: AppColors.cLight, label: 'التاريخ',    value: 'الأحد، 6 أبريل 2026'),
                  InfoRow(icon: Icons.access_time_rounded,   iconBg: AppColors.cLight, label: 'الوقت',      value: '10:00 صباحاً'),
                  InfoRow(icon: Icons.person_rounded,        iconBg: AppColors.cLight, label: 'الطبيب',     value: 'د. سالم العتيبي'),
                  InfoRow(icon: Icons.medical_services_rounded, iconBg: AppColors.cLight, label: 'التخصص', value: 'أسنان تجميلية'),
                  InfoRow(icon: Icons.credit_card_rounded,   iconBg: AppColors.cLight, label: 'رسوم الضمان', value: '5.000 د.ك ✓', isLast: true),
                ])),
              ),
            ),

            // ── Patient health info ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('معلومات المريض', style: AppTextStyles.label),
                  const SizedBox(height: 14),
                  InfoRow(icon: Icons.cake_rounded,         iconBg: AppColors.pLight,   label: 'تاريخ الميلاد',    value: '1990/05/14'),
                  InfoRow(icon: Icons.bloodtype_rounded,    iconBg: AppColors.redLight, label: 'فصيلة الدم',       value: 'O+'),
                  InfoRow(icon: Icons.history_rounded,      iconBg: AppColors.cLight,   label: 'الزيارات السابقة', value: '3 زيارات'),
                  InfoRow(icon: Icons.medication_rounded,   iconBg: AppColors.greenLight, label: 'الحساسية',       value: 'لا يوجد', isLast: true),
                ])),
              ),
            ),

            // ── Medical note ──────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: AppCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ملاحظة طبية', style: AppTextStyles.label),
                  const SizedBox(height: 12),
                  TextFormField(
                    maxLines: 3,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(hintText: 'أضف ملاحظة طبية للمريض...'),
                  ),
                  const SizedBox(height: 12),
                  AppButton(label: '💾 حفظ الملاحظة', bg: AppColors.cPrimary),
                ])),
              ),
            ),

            // ── Dynamic Action buttons ───────────────────────
            _buildActionButtons(),
          ]),
    );
  }

  Widget _buildActionButtons() {
    List<Widget> buttons = [];
    switch (_status) {
      case ApptStatus.pending:
        buttons = [
          _ActionBtn('قبول الموعد', Icons.check_box_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () => setState(() => _status = ApptStatus.confirmed)),
          _ActionBtn('تذكير المريض', Icons.notification_important_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إعادة جدولة', Icons.calendar_month_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('رفض الطلب', Icons.block_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.confirmed:
        buttons = [
          _ActionBtn('وصل للعيادة', Icons.directions_walk_rounded, const Color(0xFF7C3AED), const Color(0xFFF3F0FF), onTap: () => setState(() => _status = ApptStatus.waiting)),
          _ActionBtn('تذكير قبل الموعد', Icons.phone_in_talk_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إعادة جدولة', Icons.calendar_month_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('إلغاء الموعد', Icons.close_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.waiting:
        buttons = [
          _ActionBtn('إتمام الموعد', Icons.check_circle_rounded, AppColors.green, AppColors.greenLight, onTap: () => setState(() => _status = ApptStatus.done)),
          _ActionBtn('تأجيل — ازدحام', Icons.hourglass_top_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إلغاء الموعد', Icons.close_rounded, AppColors.red, AppColors.redLight, onTap: () => setState(() => _status = ApptStatus.cancelled)),
        ];
        break;
      case ApptStatus.done:
        buttons = [
          _ActionBtn('حجز موعد متابعة', Icons.event_repeat_rounded, AppColors.pPrimary, AppColors.pLight, onTap: () {}),
          _ActionBtn('طلب تقييم', Icons.star_rounded, AppColors.amber, AppColors.amberLight, onTap: () {}),
          _ActionBtn('إضافة ملاحظة طبية', Icons.note_add_rounded, AppColors.textSub, AppColors.border, onTap: () {}),
        ];
        break;
      case ApptStatus.cancelled:
        buttons = [
          _ActionBtn('إعادة تفعيل الموعد', Icons.refresh_rounded, AppColors.cPrimary, AppColors.cLight, onTap: () => setState(() => _status = ApptStatus.pending)),
          _ActionBtn('استرداد 5.000 د.ك', Icons.payments_rounded, AppColors.green, AppColors.greenLight, onTap: () {}),
        ];
        break;
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      sliver: SliverToBoxAdapter(
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: buttons,
        ),
      ),
    );
  }


  Widget _buildActionButtonsInline() {
    final List<Widget> buttons = switch (_status) {
      ApptStatus.pending => [
        _ActionBtn('قبول الموعد',    Icons.check_box_rounded,               AppColors.cPrimary,         AppColors.cLight,    onTap: () => setState(() => _status = ApptStatus.confirmed)),
        _ActionBtn('تذكير المريض',   Icons.notification_important_rounded,   AppColors.amber,            AppColors.amberLight, onTap: () {}),
        _ActionBtn('إعادة جدولة',    Icons.calendar_month_rounded,           AppColors.pPrimary,         AppColors.pLight,    onTap: () {}),
        _ActionBtn('رفض الطلب',     Icons.block_rounded,                    AppColors.red,              AppColors.redLight,  onTap: () => setState(() => _status = ApptStatus.cancelled)),
      ],
      ApptStatus.confirmed => [
        _ActionBtn('وصل للعيادة',       Icons.directions_walk_rounded,   const Color(0xFF7C3AED), const Color(0xFFF3F0FF), onTap: () => setState(() => _status = ApptStatus.waiting)),
        _ActionBtn('تذكير قبل الموعد', Icons.phone_in_talk_rounded,      AppColors.amber,         AppColors.amberLight,    onTap: () {}),
        _ActionBtn('إعادة جدولة',      Icons.calendar_month_rounded,     AppColors.pPrimary,      AppColors.pLight,        onTap: () {}),
        _ActionBtn('إلغاء الموعد',     Icons.close_rounded,              AppColors.red,           AppColors.redLight,      onTap: () => setState(() => _status = ApptStatus.cancelled)),
      ],
      ApptStatus.waiting => [
        _ActionBtn('إتمام الموعد',  Icons.check_circle_rounded,   AppColors.green,  AppColors.greenLight, onTap: () => setState(() => _status = ApptStatus.done)),
        _ActionBtn('تأجيل — ازدحام', Icons.hourglass_top_rounded, AppColors.amber,  AppColors.amberLight, onTap: () {}),
        _ActionBtn('إلغاء الموعد', Icons.close_rounded,           AppColors.red,    AppColors.redLight,   onTap: () => setState(() => _status = ApptStatus.cancelled)),
      ],
      ApptStatus.done => [
        _ActionBtn('حجز موعد متابعة',  Icons.event_repeat_rounded, AppColors.pPrimary,  AppColors.pLight,    onTap: () {}),
        _ActionBtn('طلب تقييم',        Icons.star_rounded,          AppColors.amber,     AppColors.amberLight, onTap: () {}),
        _ActionBtn('إضافة ملاحظة طبية', Icons.note_add_rounded,    AppColors.textSub,   AppColors.border,    onTap: () {}),
      ],
      ApptStatus.cancelled => [
        _ActionBtn('إعادة تفعيل الموعد', Icons.refresh_rounded,   AppColors.cPrimary, AppColors.cLight,    onTap: () => setState(() => _status = ApptStatus.pending)),
        _ActionBtn('استرداد 5.000 د.ك', Icons.payments_rounded,    AppColors.green,    AppColors.greenLight, onTap: () {}),
      ],
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Wrap(spacing: 10, runSpacing: 10, children: buttons),
    );
  }

}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionBtn(this.label, this.icon, this.color, this.bg, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700).copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _ContactBtn extends StatelessWidget {
  final String iconPath;
  final Color bg, iconColor;
  const _ContactBtn(this.iconPath, this.bg, this.iconColor);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: Image.asset(iconPath, width: 17, height: 17),
      ),
    );
  }
}