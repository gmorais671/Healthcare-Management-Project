import 'package:healthcare_management_platform/features/patient/data/models/consultation_model.dart';
import 'package:healthcare_management_platform/features/patient/data/models/patient_background_model.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient.dart';

class PatientModel extends Patient{
  const PatientModel({
    required super.id,
    required super.name,
    required super.birthDate,
    super.gender,
    super.lastConsultationAt,
    super.consultations,
    super.background,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    final consultationsJson = (json['consultations'] as List?) ?? [];
    DateTime? lastConsultationDate;

    if (consultationsJson.isNotEmpty) {
      final createdAtStr = consultationsJson.first['created_at']?.toString();
      if (createdAtStr != null && createdAtStr.isNotEmpty) {
        lastConsultationDate = DateTime.tryParse(createdAtStr);
      }
    }

    return PatientModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      birthDate: DateTime.tryParse(json['birth_date']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      gender: json['gender']?.toString(),
      lastConsultationAt: lastConsultationDate,
      consultations: consultationsJson
          .map((e) => ConsultationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      background: ((json['patient_background'] as List?) ?? [])
          .map((e) => PatientBackgroundModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
