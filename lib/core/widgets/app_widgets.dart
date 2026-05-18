import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_colors/app_colors.dart';
import 'package:untitled7/generated/assets.dart';

// ── Text Styles ────────────────────────────────────────────────────────────

class AppTextStyles {
  static TextStyle get _b => GoogleFonts.cairo();
  static TextStyle get h1     => _b.copyWith(fontSize: 28, fontWeight: FontWeight.w900);
  static TextStyle get h2     => _b.copyWith(fontSize: 22, fontWeight: FontWeight.w800);
  static TextStyle get h3     => _b.copyWith(fontSize: 18, fontWeight: FontWeight.w800);
  static TextStyle get h4     => _b.copyWith(fontSize: 16, fontWeight: FontWeight.w700);
  static TextStyle get body   => _b.copyWith(fontSize: 14, fontWeight: FontWeight.w400);
  static TextStyle get bodyMd => _b.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  static TextStyle get bodySm => _b.copyWith(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSub);
  static TextStyle get caption=> _b.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSub);
  static TextStyle get label  => _b.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textHint, letterSpacing: 0.5);
  static TextStyle get btn    => _b.copyWith(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white);
}

class AppRadius {
  static const double xs   = 8;
  static const double sm   = 12;
  static const double md   = 16;
  static const double lg   = 20;
  static const double pill = 50;
  static const double full = 999;
}

// ── AppButton ──────────────────────────────────────────────────────────────

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? bg;
  final Color? textColor;
  final double height;
  final bool isLoading;
  final IconData? icon;

  const AppButton({
    super.key, required this.label,
    this.onTap, this.bg, this.textColor,
    this.height = 52, this.isLoading = false, this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg ?? AppColors.pPrimary,
          foregroundColor: textColor ?? AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
                Text(label, style: AppTextStyles.btn.copyWith(color: textColor ?? AppColors.white)),
              ]),
      ),
    );
  }
}

// ── AppCard ────────────────────────────────────────────────────────────────

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final double radius;
  final VoidCallback? onTap;

  const AppCard({
    super.key, required this.child,
    this.padding, this.color, this.borderColor,
    this.shadows, this.radius = AppRadius.lg, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: shadows ?? AppColors.cardShadow,
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(radius), child: box),
      );
    }
    return box;
  }
}

// ── GradientHeader ─────────────────────────────────────────────────────────

class GradientHeader extends StatelessWidget {
  final Widget child;
  final Gradient gradient;
  final double bottomPadding;

  const GradientHeader({
    super.key, required this.child,
    this.gradient = AppColors.patientGradient,
    this.bottomPadding = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(gradient: gradient),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        right: 20, left: 20, bottom: bottomPadding,
      ),
      child: child,
    );
  }
}

// ── GhostBackButton ────────────────────────────────────────────────────────

class GhostBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const GhostBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).pop(),
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2), shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 16),
      ),
    );
  }
}

// ── AppBackButton (on white bg) ────────────────────────────────────────────

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const AppBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).pop(),
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.pMid, width: 1.5),
        ),
        child: const Icon(Icons.arrow_back_ios_rounded, size: 15, color: AppColors.pPrimary),
      ),
    );
  }
}

// ── SectionRow ─────────────────────────────────────────────────────────────

class SectionRow extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionRow({super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(children: [
        Text(title, style: AppTextStyles.h4),
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionLabel!, style: AppTextStyles.bodySm.copyWith(color: AppColors.pPrimary, fontWeight: FontWeight.w700)),
          ),
      ]),
    );
  }
}

// ── InfoRow (booking detail row) ───────────────────────────────────────────

class InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final String value;
  final bool isLast;

  const InfoRow({
    super.key, required this.icon, required this.iconBg,
    required this.label, required this.value, this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: AppColors.pPrimary),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTextStyles.label),
            const SizedBox(height: 1),
            Text(value, style: AppTextStyles.bodyMd),
          ]),
        ]),
      ),
      if (!isLast) const Divider(height: 1, color: AppColors.border),
    ]);
  }
}
// ── StatusBadge ────────────────────────────────────────────────────────────

enum ApptStatus { confirmed, pending, waiting, done, cancelled }

extension ApptStatusX on ApptStatus {
  static ApptStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed': return ApptStatus.confirmed;
      case 'waiting':   return ApptStatus.waiting;
      case 'done':
      case 'completed': return ApptStatus.done;
      case 'cancelled': return ApptStatus.cancelled;
      default:          return ApptStatus.pending;
    }
  }
}

class StatusBadge extends StatelessWidget {
  final ApptStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, color) = switch (status) {
      ApptStatus.confirmed => ('مؤكد ✓',   AppColors.cLight,      AppColors.cPrimary),
      ApptStatus.pending   => ('منتظر ⏳',  AppColors.amberLight,  AppColors.amber),
      ApptStatus.waiting   => ('بالعيادة🚶',  const Color(0xFFF3F0FF), const Color(0xFF7C3AED)),
      ApptStatus.done      => ('تم ✓',      AppColors.greenLight,  AppColors.green),
      ApptStatus.cancelled => ('ملغي ✕',   AppColors.redLight,    AppColors.red),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Text(label, style: AppTextStyles.label.copyWith(color: color, fontSize: 11)),
    );
  }
}

// ── ClinicCard ─────────────────────────────────────────────────────────────

class ClinicCard extends StatelessWidget {
  final String emoji;
  final Color emojiBg;
  final String name;
  final String spec;
  final double rating;
  final String distance;
  final String duration;
  final bool availableToday;
  final VoidCallback? onTap;

  const ClinicCard({
    super.key,
    required this.emoji, required this.emojiBg, required this.name,
    required this.spec, required this.rating, required this.distance,
    required this.duration, this.availableToday = false, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Row(children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(color: emojiBg, borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: AppTextStyles.bodyMd.copyWith(fontSize: 15)),
            const SizedBox(height: 3),
            Text(spec, style: AppTextStyles.caption),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.amberLight, borderRadius: BorderRadius.circular(AppRadius.full)),
            child: Text('⭐ $rating', style: AppTextStyles.label.copyWith(color: AppColors.amber, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _Badge('📍 $distance'),
          const SizedBox(width: 8),
          _Badge('⏱ $duration'),
          const Spacer(),
          if (availableToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.pLight, borderRadius: BorderRadius.circular(AppRadius.full)),
              child: Text('متاح اليوم', style: AppTextStyles.label.copyWith(color: AppColors.pPrimary, fontSize: 11)),
            ),
        ]),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Text(text, style: AppTextStyles.label.copyWith(color: AppColors.textSub, fontSize: 11)),
    );
  }
}

// ── PatientBottomNav ───────────────────────────────────────────────────────

class PatientBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const PatientBottomNav({super.key, required this.index, required this.onTap});

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'الرئيسية'),
    (Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'مواعيدي'),
    (Icons.search_rounded, Icons.search_rounded, 'بحث'),
    (Icons.person_rounded, Icons.person_outline_rounded, 'حسابي'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.of(context).padding.bottom + 8),
      child: Row(
        children: List.generate(_items.length, (i) => _PatientNavItem(
          activeIcon: _items[i].$1,
          inactiveIcon: _items[i].$2,
          label: _items[i].$3,
          isActive: index == i,
          onTap: () => onTap(i),
        )),
      ),
    );
  }
}

class _PatientNavItem extends StatelessWidget {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _PatientNavItem({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.pPrimary : AppColors.textHint;
    final icon = isActive ? activeIcon : inactiveIcon;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedScale(
            scale: isActive ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.label.copyWith(color: color, fontSize: 10)),
        ]),
      ),
    );
  }
}

// ── SettingsItem ───────────────────────────────────────────────────────────

class SettingsItem extends StatelessWidget {
  final Color iconBg;
  final IconData? icon;
  final String? iconAsset;   // PNG asset path — preferred over [icon]
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsItem({
    super.key,
    required this.iconBg, required this.label,
    this.icon, this.iconAsset,
    this.value, this.trailing, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget iconWidget;
    if (iconAsset != null) {
      iconWidget = Image.asset(iconAsset!, width: 18, height: 18);
    } else {
      iconWidget = Icon(icon ?? Icons.circle, size: 18, color: AppColors.pPrimary);
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
            child: Center(child: iconWidget),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600))),
          if (value != null) Text(value!, style: AppTextStyles.caption),
          const SizedBox(width: 4),
          trailing ?? const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textHint),
        ]),
      ),
    );
  }
}



