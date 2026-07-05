import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare_management_platform/features/patient/data/models/patient_model.dart';

void main() {
  group('PatientModel.fromJson', () {
    test('deve mapear corretamente um JSON completo com consulta', () {
      final json = {
        'id': '1',
        'name': 'Sr. João da Silva',
        'birth_date': '1945-05-20T00:00:00.000Z',
        'consultations': [
          {'created_at': '2026-03-10T10:00:00.000Z'},
        ],
      };

      final model = PatientModel.fromJson(json);

      expect(model.id, '1');
      expect(model.name, 'Sr. João da Silva');
      expect(model.birthDate, DateTime.parse('1945-05-20T00:00:00.000Z'));
      expect(model.lastConsultationAt, DateTime.parse('2026-03-10T10:00:00.000Z'));
    });

    test('deve mapear corretamente um JSON sem consultas', () {
      final json = {
        'id': '2',
        'name': 'Dona Maria Oliveira',
        'birth_date': '1950-05-20T00:00:00.000Z',
        'consultations': [],
      };

      final model = PatientModel.fromJson(json);

      expect(model.id, '2');
      expect(model.lastConsultationAt, isNull);
    });

    test('deve pegar apenas a primeira consulta da lista', () {
      final json = {
        'id': '3',
        'name': 'Dona Silvia',
        'birth_date': '1943-10-08T00:00:00.000Z',
        'consultations': [
          {'created_at': '2026-04-01T10:00:00.000Z'},
          {'created_at': '2026-01-01T10:00:00.000Z'},
        ],
      };

      final model = PatientModel.fromJson(json);

      expect(
        model.lastConsultationAt,
        DateTime.parse('2026-04-01T10:00:00.000Z'),
      );
    });

    test('deve converter id para String mesmo sendo número no JSON', () {
      final json = {
        'id': 42,
        'name': 'Sr. Aderbal',
        'birth_date': '1957-09-30T00:00:00.000Z',
        'consultations': [],
      };

      final model = PatientModel.fromJson(json);

      expect(model.id, '42');
      expect(model.id, isA<String>());
    });
  });
}
