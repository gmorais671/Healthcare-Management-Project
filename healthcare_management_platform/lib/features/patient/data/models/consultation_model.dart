import 'package:healthcare_management_platform/features/patient/domain/entities/consultation.dart';
import 'consultation_snapshot_model.dart';

class ConsultationModel extends Consultation {
  const ConsultationModel({
    required super.id,
    required super.patientId,
    required super.doctorId,
    required super.hma,
    required super.conduct,
    required super.createdAt,
    required super.snapshots,
  });

  factory ConsultationModel.fromJson(Map<String, dynamic> json) {
    final snapshotsJson = (json['consultation_snapshots'] as List?) ?? [];

    return ConsultationModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      doctorId: json['doctor_id']?.toString() ?? '',
      hma: json['hma']?.toString() ?? '',
      conduct: json['conduct']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      snapshots: snapshotsJson
          .map((e) => ConsultationSnapshotModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
