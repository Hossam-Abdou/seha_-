import 'specialty_model.dart';
import 'working_hours_model.dart';

class DoctorModel {
  final String id;
  final String clinicId;
  final String name;
  final SpecialtyModel? specialty;
  final String? bio;
  final String? gender;
  final bool? isAvailable;
  final int? yearsExperience;
  final WorkingHoursModel? workingHours;

  DoctorModel({
    required this.id,
    required this.clinicId,
    required this.name,
    this.specialty,
    this.bio,
    this.gender,
    this.isAvailable,
    this.yearsExperience,
    this.workingHours,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id']?.toString() ?? '',
      clinicId: json['clinic_id']?.toString() ?? '',
      name: json['name'] ?? '',
      specialty: json['specialty'] != null ? SpecialtyModel.fromJson(json['specialty']) : null,
      bio: json['bio'],
      gender: json['gender'],
      isAvailable: json['is_available'],
      yearsExperience: json['years_experience'] != null 
          ? int.tryParse(json['years_experience'].toString()) 
          : null,
      // Inside DoctorModel.fromJson
      workingHours: json['working_hours'] != null
          ? WorkingHoursModel.fromJson(json['working_hours'])
          : null,
      // workingHours: json['working_hours'] != null ? WorkingHoursModel.fromJson(json['working_hours']) : null,
    );
  }
}
