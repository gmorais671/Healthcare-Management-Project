import 'package:healthcare_management_platform/features/patient/domain/entities/patient.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';

abstract class PatientRepository {
  Future<List<Patient>> getPatients();
  Future<Patient> getPatientById(String id);
  Future<void> updatePatientBackgrounds(String patientId, List<PatientBackground> backgrounds);
  Future<void> createConsultation({
    required String patientId,
    required String hma,
    String? conduct,
  });
  Future<void> createPatient({
    required String name,
    required DateTime birthDate,
    required String gender,
  });
}
