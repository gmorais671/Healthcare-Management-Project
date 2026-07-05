import 'package:healthcare_management_platform/features/patient/domain/entities/consultation.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';

class Patient {
  final String id;
  final String name;
  final DateTime birthDate;
  final String? gender;
  final DateTime? lastConsultationAt;
  final List<Consultation> consultations;
  final List<PatientBackground> background;

  const Patient({
    required this.id,
    required this.name,
    required this.birthDate,
    this.gender,
    this.lastConsultationAt,
    this.consultations = const [],
    this.background = const [],
  });

  int ageAt(DateTime today) {
    int age = today.year - birthDate.year;

    final hasHadBirthdayThisYear = today.month > birthDate.month ||
        (today.month == birthDate.month && today.day >= birthDate.day);

    if (!hasHadBirthdayThisYear) age--;

    return age;
  }

  int get age => ageAt(DateTime.now());
}
