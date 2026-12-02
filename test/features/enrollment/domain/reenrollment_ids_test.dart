import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/reenrollment_ids.dart';

void main() {
  // Valeur de référence calculée par `uuid.uuid5` de Python, la recette du
  // serveur (NameBasedIds) : 16 octets de l'uuid élève, puis le nom en UTF-8.
  test('même uuid5 que le serveur', () {
    expect(
      ReenrollmentIds.enrollmentId(
        studentId: '3f2a9c1e-5b7d-4e8a-9c21-7d4e5f6a8b90',
        targetAcademicYearId: '7d4e5f6a-0000-4e8a-9c21-3f2a9c1e5b7d',
      ),
      '69019fe0-687d-505c-9ddd-ee00e3e50031',
    );
  });

  test('la casse de l\'uuid saisi ne change rien', () {
    expect(
      ReenrollmentIds.enrollmentId(
        studentId: '3F2A9C1E-5B7D-4E8A-9C21-7D4E5F6A8B90',
        targetAcademicYearId: '7D4E5F6A-0000-4E8A-9C21-3F2A9C1E5B7D',
      ),
      '69019fe0-687d-505c-9ddd-ee00e3e50031',
    );
  });
}
