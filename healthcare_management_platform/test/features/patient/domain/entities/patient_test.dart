import 'package:flutter_test/flutter_test.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/patient.dart';

void main() {
  group('Patient.ageAt', () {
    test('deve retornar a idade correta quando já fez aniversário no ano', () {
      final patient = Patient(
        id: '1',
        name: 'Sr. João',
        birthDate: DateTime(1945, 5, 20),
      );

      final age = patient.ageAt(DateTime(2026, 10, 1));

      expect(age, 81);
    });

    test('deve retornar a idade correta quando ainda não fez aniversário no ano', () {
      final patient = Patient(
        id: '1',
        name: 'Sr. João',
        birthDate: DateTime(1945, 12, 20),
      );

      final age = patient.ageAt(DateTime(2026, 10, 1));

      expect(age, 80);
    });

    test('deve retornar a idade correta no dia do aniversário', () {
      final patient = Patient(
        id: '1',
        name: 'Sr. João',
        birthDate: DateTime(1945, 10, 1),
      );

      final age = patient.ageAt(DateTime(2026, 10, 1));

      expect(age, 81);
    });
  });
}
