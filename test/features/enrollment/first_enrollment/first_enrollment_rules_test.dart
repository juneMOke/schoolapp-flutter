import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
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

  group('pastille des frais (contrat §2.5)', () {
    FeeStatus status(int due, int paid) =>
        CurrencyFees(currency: 'USD', dueCents: due, paidCents: paid).status;

    test('soldé, exonéré, rien versé, en partie', () {
      expect(status(6000, 6000), FeeStatus.paid);
      expect(status(0, 0), FeeStatus.paid);
      expect(status(6000, 0), FeeStatus.nothingPaid);
      expect(status(6000, 100), FeeStatus.partial);
    });

    test('les devises se rangent USD, CDF, puis les autres', () {
      final fees = YearFees(const [
        CurrencyFees(currency: 'EUR', dueCents: 1, paidCents: 0),
        CurrencyFees(currency: 'CDF', dueCents: 1, paidCents: 0),
        CurrencyFees(currency: 'USD', dueCents: 1, paidCents: 0),
      ]);
      expect(fees.byCurrency.map((l) => l.currency), ['USD', 'CDF', 'EUR']);
      expect(fees.remainingIn('XAF'), 0);
    });
  });
}
