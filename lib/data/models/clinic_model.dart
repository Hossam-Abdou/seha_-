import 'specialty_model.dart';

class ClinicModel {
  final String id;
  final String phone;
  final String name;
  final SpecialtyModel? specialty;
  final String? location;
  final double? price;
  final double? rating;
  final String? workingHours;
  final String? about;
  final bool? isAvailable;

  ClinicModel({
    required this.id,
    required this.phone,
    required this.name,
    this.specialty,
    this.location,
    this.price,
    this.rating,
    this.workingHours,
    this.about,
    this.isAvailable,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['id']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      name: json['name'] ?? '',
      specialty: json['specialty'] != null ? SpecialtyModel.fromJson(json['specialty']) : null,
      location: json['location'] ?? json['area'],
      price: json['price'] != null ? double.tryParse(json['price'].toString()) : null,
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
      workingHours: json['working_hours'],
      about: json['about'],
      isAvailable: json['is_available'],
    );
  }
}
