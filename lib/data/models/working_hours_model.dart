class WorkingHoursModel {
  final Map<String, DayConfig?> days;

  WorkingHoursModel({required this.days});

  factory WorkingHoursModel.fromJson(Map<String, dynamic> json) {
    final Map<String, DayConfig?> daysMap = {};
    // Iterate through days (monday, tuesday, etc.)
    json.forEach((key, value) {
      if (value != null && value is Map<String, dynamic>) {
        daysMap[key] = DayConfig.fromJson(value);
      } else {
        daysMap[key] = null;
      }
    });
    return WorkingHoursModel(days: daysMap);
  }
}

class DayConfig {
  final bool isOpen;
  final String? from;
  final String? to;
  final String? startDate;
  final String? endDate;

  DayConfig({
    required this.isOpen,
    this.from,
    this.to,
    this.startDate,
    this.endDate,
  });

  factory DayConfig.fromJson(Map<String, dynamic> json) {
    return DayConfig(
      isOpen: json['isOpen'] ?? false,
      from: json['from'],       // New format
      to: json['to'],           // New format
      startDate: json['start_date'], // Old format
      endDate: json['end_date'],     // Old format
    );
  }

  String get timeString {
    if (!isOpen) return "مغلق";

    // 1. Try New Format ("from": "09:00")
    if (from != null && to != null) {
      return "$from - $to";
    }

    // 2. Try Old Format ("start_date": "2024-05-25T09:00:00.000Z")
    if (startDate != null && endDate != null) {
      try {
        final DateTime start = DateTime.parse(startDate!).toLocal();
        final DateTime end = DateTime.parse(endDate!).toLocal();

        final String s = "${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}";
        final String e = "${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}";

        return "$s - $e";
      } catch (e) {
        return "غير محدد";
      }
    }

    return "غير محدد";
  }
}