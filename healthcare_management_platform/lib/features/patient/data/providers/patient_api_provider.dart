import 'package:dio/dio.dart';

class PatientApiProvider {
  final Dio dio;

  PatientApiProvider(this.dio);

  Future<List<dynamic>> getPatients() async {
    final response = await dio.get('/patients');
    return response.data;
  }

  Future<Map<String, dynamic>> getPatientById(String id) async {
    final response = await dio.get('/patients/$id');
    return response.data;
  }

  Future<void> createPatient(Map<String, dynamic> data) async {
    await dio.post('/patients', data: data);
  }

  Future<void> updatePatientBackgrounds(
    String patientId,
    List<Map<String, String>> backgrounds,
  ) async {
    await dio.put(
      '/patients/$patientId/backgrounds',
      data: {'backgrounds': backgrounds},
    );
  }

  Future<void> postConsultation({
    required String patientId,
    required String hma,
    String? conduct,
  }) async {
    await dio.post('/consultations', data: {
      'patient_id': patientId,
      'hma': hma,
      if (conduct != null && conduct.isNotEmpty) 'conduct': conduct,
    });
  }
}
