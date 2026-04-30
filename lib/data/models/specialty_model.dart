class SpecialtyModel {
  final String id;
  final String name;
  final String nameEn;
  final String icon;

  SpecialtyModel({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.icon,
  });

  factory SpecialtyModel.fromJson(Map<String, dynamic> json) {
    return SpecialtyModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      nameEn: json['name_en'] ?? '',
      icon: json['icon'] ?? '',
    );
  }
}
