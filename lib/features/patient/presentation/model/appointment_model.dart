import 'package:flutter/material.dart';

class AppointmentModel {
  final String id;
  final String clinicName;
  final String doctorName;
  final String specialty;
  final String date;         // e.g. 'الأحد 6 أبريل'
  final String time;         // e.g. '10:00 ص'
  final String location;     // e.g. 'السالمية'
  final String status;       // 'confirmed' | 'pending' | 'waiting' | 'done' | 'cancelled'
  final double price;        // KWD
  final String clinicIconPath;
  final Color iconBg;
  final String bookingRef;   // e.g. '#MW-2026-0001'

  const AppointmentModel({
    required this.id,
    required this.clinicName,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.location,
    required this.status,
    required this.price,
    required this.clinicIconPath,
    required this.iconBg,
    required this.bookingRef,
  });
}