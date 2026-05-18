import 'specialty_model.dart';

class ClinicModel {
  final String id;
  final String phone;
  final String name;
  final SpecialtyModel? specialty;
  final String? location;  // area/district e.g. "السالمية"
  final String? area;      // governorate e.g. "محافظة حولي"
  final String? addressDetails; // street/building details
  final String? email;
  final double? price;
  final double? consultationFee;
  final String? currency;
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
    this.area,
    this.addressDetails,
    this.email,
    this.price,
    this.consultationFee,
    this.currency,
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
      specialty: json['specialty'] != null
          ? SpecialtyModel.fromJson(json['specialty'] as Map<String, dynamic>)
          : null,
      location: json['location']?.toString(),
      area: json['area']?.toString(),
      addressDetails: json['address_details']?.toString(),
      email: json['email']?.toString(),
      price: json['price'] != null ? double.tryParse(json['price'].toString()) : null,
      consultationFee: json['consultation_fee'] != null
          ? double.tryParse(json['consultation_fee'].toString())
          : null,
      currency: json['currency']?.toString() ?? 'KWD',
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
      workingHours: json['working_hours']?.toString(),
      about: json['about']?.toString(),
      isAvailable: json['is_available'] as bool?,
    );
  }

  ClinicModel copyWith({
    String? id, String? phone, String? name, SpecialtyModel? specialty,
    String? location, String? area, String? addressDetails, String? email,
    double? price, double? consultationFee, String? currency,
    double? rating, String? workingHours, String? about, bool? isAvailable,
  }) {
    return ClinicModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      location: location ?? this.location,
      area: area ?? this.area,
      addressDetails: addressDetails ?? this.addressDetails,
      email: email ?? this.email,
      price: price ?? this.price,
      consultationFee: consultationFee ?? this.consultationFee,
      currency: currency ?? this.currency,
      rating: rating ?? this.rating,
      workingHours: workingHours ?? this.workingHours,
      about: about ?? this.about,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
