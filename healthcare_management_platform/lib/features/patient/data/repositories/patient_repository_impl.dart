import 'package:healthcare_management_platform/features/patient/data/models/patient_model.dart';
import 'package:healthcare_management_platform/features/patient/data/providers/patient_api_provider.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient_background.dart';
import 'package:healthcare_management_platform/features/patient/domain/repositories/patient_repository.dart';

class PatientRepositoryImpl implements PatientRepository{
  final PatientApiProvider apiProvider;

  PatientRepositoryImpl(this.apiProvider);

  @override
  Future<List<Patient>> getPatients() async {
    final data = await apiProvider.getPatients();

    return data
        .map<Patient>((json) => PatientModel.fromJson(json))
        .toList();
  }

  @override
  Future<Patient> getPatientById(String id) async {
    final data = await apiProvider.getPatientById(id);
    return PatientModel.fromJson(data);
  }

  @override
  Future<void> updatePatientBackgrounds(
    String patientId,
    List<PatientBackground> backgrounds,
  ) async {
    await apiProvider.updatePatientBackgrounds(
      patientId,
      backgrounds.map((e) => {
        'type': e.type,
        'description': e.description,
      }).toList(),
    );
  }

  @override
  Future<void> createConsultation({
    required String patientId,
    required String hma,
    String? conduct,
  }) async {
    await apiProvider.postConsultation(
      patientId: patientId,
      hma: hma,
      conduct: conduct,
    );
  }

  @override
  Future<void> createPatient({
    required String name,
    required DateTime birthDate,
    required String gender,
  }) async {
    await apiProvider.createPatient({
      'name': name,
      'birth_date': birthDate.toIso8601String(),
      'gender': gender,
    });
  }
}
