import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Patient palette — teal
  static const Color pPrimary  = Color(0xFF0D6E6E);
  static const Color pPrimary2 = Color(0xFF0A5757);
  static const Color pAccent   = Color(0xFF13C4A3);
  static const Color pLight    = Color(0xFFE6F7F5);
  static const Color pMid      = Color(0xFFB2E5DE);

  // Neutrals
  static const Color white     = Color(0xFFFFFFFF);
  static const Color bg        = Color(0xFFF8FAFA);
  static const Color card      = Color(0xFFFFFFFF);
  static const Color text      = Color(0xFF0F2027);
  static const Color textSub   = Color(0xFF4B6A6A);
  static const Color textHint  = Color(0xFF99BABA);
  static const Color border    = Color(0x1A0D6E6E);

  // Status
  static const Color red       = Color(0xFFDC2626);
  static const Color redLight  = Color(0xFFFEF2F2);
  static const Color amber     = Color(0xFFD97706);
  static const Color amberLight= Color(0xFFFFFBEB);
  static const Color green     = Color(0xFF16A34A);
  static const Color greenLight= Color(0xFFF0FDF4);
  static const Color cPrimary  = Color(0xFF1E3A8A);
  static const Color cAccent   = Color(0xFF3B82F6);
  static const Color cLight    = Color(0xFFEFF6FF);

  // Gradients
  static const LinearGradient patientGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pPrimary, pAccent],
  );

  static const LinearGradient clinicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cPrimary, cAccent],
  );

  static const LinearGradient patientCardGradient = LinearGradient(
    begin: Alignment(-1, -1),
    end: Alignment(1, 1),
    colors: [Color(0xFFE6F7F5), Color(0xFFF0FAFA)],
  );

  static const LinearGradient clinicCardGradient = LinearGradient(
    begin: Alignment(-1, -1),
    end: Alignment(1, 1),
    colors: [Color(0xFFEFF6FF), Color(0xFFF0F4FF)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment(-0.5, -1),
    end: Alignment(0.5, 1),
    colors: [Color(0xFF0D6E6E), Color(0xFF0A9494), Color(0xFF13C4A3)],
    stops: [0.0, 0.55, 1.0],
  );

  // Shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(color: pPrimary.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> get cardShadowLg => [
    BoxShadow(color: pPrimary.withOpacity(0.13), blurRadius: 40, offset: const Offset(0, 12)),
  ];
}
