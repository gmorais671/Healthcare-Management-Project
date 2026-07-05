import 'package:healthcare_management_platform/features/patient/domain/entities/consultation_snapshot.dart';

class ConsultationSnapshotModel extends ConsultationSnapshot {
  const ConsultationSnapshotModel({
    required super.id,
    required super.consultationId,
    required super.type,
    required super.description,
  });

  factory ConsultationSnapshotModel.fromJson(Map<String, dynamic> json) {
    return ConsultationSnapshotModel(
      id: json['id']?.toString() ?? '',
      consultationId: json['consultation_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}
