import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_rules.dart';

void main() {
  group('R7 — matricule complet', () {
    test('les deux formes réelles sont complètes', () {
      expect(
        FirstEnrollmentRules.isCompleteMatricule('GO-2026-000137'),
        isTrue,
      );
      expect(FirstEnrollmentRules.isCompleteMatricule('go-p4-000137'), isTrue);
      expect(
        FirstEnrollmentRules.isCompleteMatricule(' CSE-2026-000001 '),
        isTrue,
      );
    });

    test('une saisie en cours ne l’est pas', () {
      expect(
        FirstEnrollmentRules.isCompleteMatricule('GO-2026-00013'),
        isFalse,
      );
      expect(FirstEnrollmentRules.isCompleteMatricule('GO-26-0142'), isFalse);
      expect(FirstEnrollmentRules.isCompleteMatricule(''), isFalse);
    });
  });
}
