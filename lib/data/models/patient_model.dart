class PatientModel {
  final String id;
  final String phone;
  final String name;
  final String? email;
  final String? bloodType;
  final String? gender;
  final String? birthDate;
  final String? allergies;

  PatientModel({
    required this.id,
    required this.phone,
    required this.name,
    this.email,
    this.bloodType,
    this.gender,
    this.birthDate,
    this.allergies,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      bloodType: json['blood_type'],
      gender: json['gender'],
      birthDate: json['birth_date'],
      allergies: json['allergies'],
    );
  }
}
