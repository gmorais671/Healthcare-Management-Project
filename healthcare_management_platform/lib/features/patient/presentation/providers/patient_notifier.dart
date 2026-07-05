import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:healthcare_management_platform/features/patient/di/patient_providers.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient.dart';

class PatientNotifier extends AsyncNotifier<List<Patient>>{
  @override
  FutureOr<List<Patient>> build() {
    return fetchPatients();
  }

  Future<List<Patient>> fetchPatients() async {
    final repository = ref.read(patientRepositoryProvider);
    return await repository.getPatients();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => fetchPatients());
  }
}

final patientNotifierProvider = AsyncNotifierProvider<PatientNotifier, List<Patient>>(() {
  return PatientNotifier();
});

final patientSearchProvider = StateProvider<String>((ref) => '');

final filteredPatientsProvider = Provider<AsyncValue<List<Patient>>>((ref) {
  final patientsAsync = ref.watch(patientNotifierProvider);
  final search = ref.watch(patientSearchProvider);

  return patientsAsync.whenData((patients){
    if(search.isEmpty) return patients;

    return patients
        .where((p) => p.name.toLowerCase().contains(search.toLowerCase()))
        .toList();
  });
});
