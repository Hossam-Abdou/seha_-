import 'clinic_model.dart';
import 'appointment_model.dart';

class ClinicHomeModel {
  final ClinicModel clinic;
  final ClinicHomeStatsModel stats;
  final List<AppointmentModel> upcomingAppointments;

  ClinicHomeModel({
    required this.clinic,
    required this.stats,
    required this.upcomingAppointments,
  });

  factory ClinicHomeModel.fromJson(Map<String, dynamic> json) {
    return ClinicHomeModel(
      clinic: ClinicModel.fromJson(json['clinic']),
      stats: ClinicHomeStatsModel.fromJson(json['stats']),
      upcomingAppointments: (json['upcoming_appointments'] as List? ?? [])
          .map((e) => AppointmentModel.fromJson(e))
          .toList(),
    );
  }
}

class ClinicHomeStatsModel {
  final int todayTotal;
  final int pending;
  final int completed;
  final int cancelled;
  final int completionRate;

  ClinicHomeStatsModel({
    required this.todayTotal,
    required this.pending,
    required this.completed,
    required this.cancelled,
    required this.completionRate,
  });

  factory ClinicHomeStatsModel.fromJson(Map<String, dynamic> json) {
    return ClinicHomeStatsModel(
      todayTotal: json['today_total'] ?? 0,
      pending: json['pending'] ?? 0,
      completed: json['completed'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      completionRate: (json['completion_rate'] as num?)?.toInt() ?? 0,
    );
  }
}
