class MedicalRecordModel {
  final String id;
  final String patientId;
  final String clinicId;
  final String? diagnosis;
  final String? medicines;
  final String? procedure;
  final String? notes;
  final String? visitType;
  final String? followUp;
  final double? fee;
  final String? date;

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.clinicId,
    this.diagnosis,
    this.medicines,
    this.procedure,
    this.notes,
    this.visitType,
    this.followUp,
    this.fee,
    this.date,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      clinicId: json['clinic_id']?.toString() ?? '',
      diagnosis: json['diagnosis'],
      medicines: json['medicines'],
      procedure: json['procedure'],
      notes: json['notes'],
      visitType: json['visit_type'],
      followUp: json['follow_up'],
      fee: json['fee'] != null ? double.tryParse(json['fee'].toString()) : null,
      date: json['date'],
    );
  }
}
