import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers/patient_api_provider.dart';
import '../data/repositories/patient_repository_impl.dart';
import '../domain/entities/patient.dart';
import '../domain/repositories/patient_repository.dart';
import '../../../core/api_client.dart';

final patientApiProvider = Provider<PatientApiProvider>((ref) {
  final dio = ref.read(apiClientProvider);
  return PatientApiProvider(dio);
});

final patientRepositoryProvider = Provider<PatientRepository>((ref) {
  final api = ref.read(patientApiProvider);
  return PatientRepositoryImpl(api);
});

final patientDetailProvider = FutureProvider.family<Patient, String>((ref, id) {
  return ref.read(patientRepositoryProvider).getPatientById(id);
});
