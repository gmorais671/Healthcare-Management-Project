import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';

class PatientBackgroundModel extends PatientBackground {
  const PatientBackgroundModel({
    required super.id,
    required super.patientId,
    required super.type,
    required super.description,
    required super.createdAt,
  });

  factory PatientBackgroundModel.fromJson(Map<String, dynamic> json) {
    return PatientBackgroundModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
