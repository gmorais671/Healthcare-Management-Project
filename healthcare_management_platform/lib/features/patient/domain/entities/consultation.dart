import 'consultation_snapshot.dart';

class Consultation {
  final String id;
  final String patientId;
  final String doctorId;
  final String? hma;
  final String? conduct;
  final DateTime createdAt;
  final List<ConsultationSnapshot> snapshots;

  const Consultation({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.hma,
    required this.conduct,
    required this.createdAt,
    required this.snapshots,
  });
}
