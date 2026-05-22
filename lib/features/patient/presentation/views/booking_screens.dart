import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/routes.dart';
import '../../../../core/app_colors/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'package:untitled7/generated/assets.dart';

import '../../../../data/models/doctor_model.dart';
import '../cubits/patient_cubit.dart';

// ═══════════════════════════════════════════════════════════════════
// BOOK APPOINTMENT SCREEN
// [Routes.bookAppointment] — arguments: String clinicId
// ═══════════════════════════════════════════════════════════════════

class BookAppointmentScreen extends StatefulWidget {
  final String clinicId, doctorId, date, time;
  const BookAppointmentScreen({
    super.key,
    required this.clinicId,
    required this.doctorId,
    required this.date,
    required this.time,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  int _payMethod = 0;

  static const _payMethods = [
    (Assets.iconsPaymentCard, 'بطاقة'),
    (Assets.iconsMobilePay,   'KNET'),
    (Assets.iconsApplePay,    'Apple Pay'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientCubit, PatientState>(
      listener: (context, state) {
        if (state is PatientBookingSuccess) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.appointmentConfirmation,
            (r) => r.settings.name == Routes.patientHome,
            arguments: state.appointmentId,
          );
        } else if (state is PatientError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message, style: const TextStyle(fontFamily: 'Cairo'))),
          );
        }
      },
      builder: (context, state) {
        final currentLoaded = state is PatientLoaded ? state : null;
        final clinic = currentLoaded?.selectedClinic;
        final doctor = currentLoaded?.doctors?.firstWhere((d) => d.id == widget.doctorId, orElse: () => DoctorModel(id: '', clinicId: '', name: ''));
        final isLoading = state is PatientLoading;

        final doctorName = doctor != null && doctor.name.isNotEmpty ? doctor.name : '—';
        final priceLabel = clinic?.price != null ? '${clinic!.price!.toStringAsFixed(3)} د.ك' : '— د.ك';

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            leading: AppBackButton(onTap: () => Navigator.pop(context),),
            title: Column(children: [
              Text('تأكيد الحجز', style: AppTextStyles.h4),
              Text('مراجعة بيانات موعدك', style: AppTextStyles.caption),
            ]),
            bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              // ── Booking summary ────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.pLight,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.pMid),
                ),
                child: Column(children: [
                  InfoRow(icon: Icons.local_hospital_rounded, iconBg: AppColors.white, label: 'العيادة', value: clinic?.name ?? '—'),
                  InfoRow(icon: Icons.person_rounded,          iconBg: AppColors.white, label: 'الطبيب',  value: doctorName),
                  InfoRow(icon: Icons.calendar_today_rounded,  iconBg: AppColors.white, label: 'التاريخ', value: widget.date),
                  InfoRow(icon: Icons.access_time_rounded,     iconBg: AppColors.white, label: 'الوقت',   value: widget.time, isLast: true),
                ]),
              ),
              const SizedBox(height: 16),

              // ── Payment card ───────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('رسوم ضمان الحجز', style: AppTextStyles.bodyMd),
                  const SizedBox(height: 14),
                  Row(children: [
                    Text('المبلغ المطلوب', style: AppTextStyles.bodySm),
                    const Spacer(),
                    Text(priceLabel, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.pPrimary, fontFamily: 'Cairo')),
                  ]),
                  const Divider(height: 24, color: AppColors.border),
                  Text('طريقة الدفع', style: AppTextStyles.bodyMd),
                  const SizedBox(height: 12),
                  Row(children: List.generate(_payMethods.length, (i) {
                    final isActive = _payMethod == i;
                    final (iconPath, label) = _payMethods[i];
                    return Expanded(child: GestureDetector(
                      onTap: () => setState(() => _payMethod = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: EdgeInsets.only(left: i < 2 ? 10 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.pLight : AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: isActive ? AppColors.pPrimary : AppColors.border, width: isActive ? 1.5 : 1),
                        ),
                        child: Column(children: [
                          Image.asset(iconPath, width: 24, height: 24),
                          const SizedBox(height: 6),
                          Text(label, style: AppTextStyles.label.copyWith(color: isActive ? AppColors.pPrimary : AppColors.textSub)),
                        ]),
                      ),
                    ));
                  })),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'تُحتسب رسوم الضمان من قيمة الكشف. في حال الإلغاء قبل 24 ساعة تُسترد كاملاً.',
                      style: AppTextStyles.caption.copyWith(height: 1.6),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'تأكيد الدفع والحجز',
                isLoading: isLoading,
                onTap: isLoading ? null : () {
                  final profile = currentLoaded?.profile;
                  if (profile != null) {
                    context.read<PatientCubit>().bookAppointment(
                      patientId: profile.id,
                      clinicId: widget.clinicId,
                      doctorId: widget.doctorId,
                      date: widget.date,
                      time: widget.time,
                    );
                  }
                },
              ),
            ]),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// APPOINTMENT CONFIRMATION (SUCCESS) SCREEN
// [Routes.appointmentConfirmation] — arguments: String appointmentId
// ═══════════════════════════════════════════════════════════════════

class AppointmentConfirmationScreen extends StatefulWidget {
  final String appointmentId;
  const AppointmentConfirmationScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentConfirmationScreen> createState() => _AppointmentConfirmationScreenState();
}

class _AppointmentConfirmationScreenState extends State<AppointmentConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PatientCubit>().fetchAppointmentDetails(widget.appointmentId, forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: BlocBuilder<PatientCubit, PatientState>(
          builder: (context, state) {
            if (state is PatientLoading || (state is PatientLoaded && state.isApptDetailLoading == true)) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is PatientLoaded) {
              final appt = state.selectedAppointment;
              if (appt == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('فشل في تحميل تفاصيل الموعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 16)),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'إعادة المحاولة',
                          onTap: () => context.read<PatientCubit>().fetchAppointmentDetails(widget.appointmentId, forceRefresh: true),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.patientHome, (_) => false),
                          child: Text('العودة للرئيسية', style: AppTextStyles.body.copyWith(color: AppColors.pPrimary, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final clinicName = appt.clinic?.name ?? '—';
              final doctorName = appt.doctor?.name ?? '—';
              final dateAndTime = '${appt.date}، ${appt.time}';
              final price = appt.clinic?.price != null 
                  ? '${appt.clinic!.price!.toStringAsFixed(3)} د.ك' 
                  : '— د.ك';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(height: 32),

                  // ── Animated success badge ─────────────────
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.5, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) => Transform.scale(scale: v, child: child),
                    child: Container(
                      width: 110, height: 110,
                      decoration: BoxDecoration(
                        color: AppColors.pLight,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.pAccent, width: 3),
                      ),
                      child: Center(
                        child: Image.asset(Assets.iconsCheckmarkDone, width: 54, height: 54),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('تم تأكيد الحجز!', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(
                    'موعدك محجوز بنجاح.\nستصلك رسالة تذكير قبل الموعد بساعة.',
                    style: AppTextStyles.bodySm.copyWith(height: 1.7),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // ── Receipt card ───────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(children: [
                      _ReceiptRow('رقم الحجز', '${appt.bookingRef ?? widget.appointmentId}', highlight: true),
                      _ReceiptRow('العيادة', clinicName),
                      _ReceiptRow('الطبيب', doctorName),
                      _ReceiptRow('التاريخ والوقت', dateAndTime),
                      _ReceiptRow('المبلغ المدفوع', price, isPrice: true),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'عرض مواعيدي',
                    onTap: () => Navigator.pushNamedAndRemoveUntil(context, Routes.patientHome, (_) => false, arguments: 1),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.patientHome, (_) => false),
                    child: Text('العودة للرئيسية', style: AppTextStyles.body.copyWith(color: AppColors.pPrimary, fontWeight: FontWeight.w700)),
                  ),
                ]),
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label, value;
  final bool highlight, isPrice;
  const _ReceiptRow(this.label, this.value, {this.highlight = false, this.isPrice = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Text(label, style: AppTextStyles.bodySm),
        const Spacer(),
        Text(value, style: AppTextStyles.bodyMd.copyWith(
          fontWeight: FontWeight.w800,
          color: (highlight || isPrice) ? AppColors.pPrimary : AppColors.text,
        )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PAYMENT SCREEN
// [Routes.payment] — arguments: String appointmentId
// ═══════════════════════════════════════════════════════════════════

class PaymentScreen extends StatefulWidget {
  final String appointmentId;
  const PaymentScreen({super.key, required this.appointmentId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethod = 0;

  static const _methods = [
    (Assets.iconsPaymentCard, 'بطاقة مدى / فيزا', '···· 4512'),
    (Assets.iconsMobilePay,   'KNET',              'المدفوعات المحلية'),
    (Assets.iconsApplePay,    'Apple Pay',         'محفظة Apple'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: AppBackButton(onTap: () => Navigator.pop(context)),
        title: Text('الدفع', style: AppTextStyles.h4),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.border)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Summary ──────────────────────────────────
          BlocBuilder<PatientCubit, PatientState>(
            builder: (context, state) {
              final appt = state is PatientLoaded ? state.selectedAppointment : null;
              final price = appt?.clinic?.price != null 
                  ? '${appt!.clinic!.price!.toStringAsFixed(3)} د.ك' 
                  : '— د.ك';
              
              return AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ملخص الدفع', style: AppTextStyles.h4),
                  const SizedBox(height: 16),
                  Row(children: [
                    Text('رسوم ضمان الحجز', style: AppTextStyles.bodySm),
                    const Spacer(),
                    Text(price, style: AppTextStyles.h3.copyWith(color: AppColors.pPrimary)),
                  ]),
                  const Divider(height: 24, color: AppColors.border),
                  Row(children: [
                    Text('الإجمالي', style: AppTextStyles.bodyMd),
                    const Spacer(),
                    Text(price, style: AppTextStyles.h2.copyWith(color: AppColors.pPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
                  ]),
                ]),
              );
            },
          ),
          const SizedBox(height: 20),

          // ── Payment methods ───────────────────────────
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('طريقة الدفع', style: AppTextStyles.h4),
              const SizedBox(height: 16),
              ...List.generate(_methods.length, (i) {
                final (iconPath, label, sub) = _methods[i];
                final isActive = _selectedMethod == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMethod = i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.pLight : AppColors.bg,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: isActive ? AppColors.pPrimary : AppColors.border, width: isActive ? 1.5 : 1),
                    ),
                    child: Row(children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.pPrimary : AppColors.white,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Center(
                          child: Image.asset(iconPath, width: 20, height: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(label, style: AppTextStyles.bodyMd),
                        Text(sub, style: AppTextStyles.caption),
                      ]),
                      const Spacer(),
                      if (isActive)
                        Image.asset(Assets.iconsCheckmarkDone, width: 20, height: 20),
                    ]),
                  ),
                );
              }),
            ]),
          ),
          const Spacer(),
          BlocBuilder<PatientCubit, PatientState>(
            builder: (context, state) {
              final appt = state is PatientLoaded ? state.selectedAppointment : null;
              final price = appt?.clinic?.price != null 
                  ? '${appt!.clinic!.price!.toStringAsFixed(3)} د.ك' 
                  : '— د.ك';
              return AppButton(
                label: 'ادفع الآن $price',
                onTap: () => Navigator.pushReplacementNamed(context, Routes.appointmentConfirmation, arguments: widget.appointmentId),
              );
            },
          ),
        ]),
      ),
    );
  }
}
