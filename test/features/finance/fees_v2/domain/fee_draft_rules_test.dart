import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';

void main() {
  group('Répartir à parts égales (R4, V5)', () {
    test('quotient entier en centimes, le reste à la dernière', () {
      expect(FeeDraftRules.splitEqually(24000, 3), [8000, 8000, 8000]);
      expect(FeeDraftRules.splitEqually(10000, 3), [3333, 3333, 3334]);
      expect(FeeDraftRules.splitEqually(2500, 2), [1250, 1250]);
    });

    test('aucune échéance : rien à répartir', () {
      expect(FeeDraftRules.splitEqually(100, 0), isEmpty);
    });
  });

  group('Indicateur sous les échéances', () {
    const two = [DraftInstallment(cents: 8000), DraftInstallment(cents: 8000)];

    test('sans total : « Saisissez d’abord le total »', () {
      expect(FeeDraftRules.balance(null, two), isA<BalanceNoTotal>());
    });

    test('il reste, dépassement, égalité', () {
      expect(
        (FeeDraftRules.balance(24000, two) as BalanceRemaining).cents,
        8000,
      );
      expect(
        (FeeDraftRules.balance(10000, two) as BalanceExceeded).cents,
        6000,
      );
      expect(FeeDraftRules.balance(16000, two), isA<BalanceEqual>());
    });
  });

  group('Contrôles (R3), dans l’ordre de la spec', () {
    final start = DateTime(2026, 9, 1);
    final end = DateTime(2027, 7, 2);
    FeeDraftProblem? check({
      String name = 'Frais de scolarité',
      int? total = 24000,
      List<DraftInstallment>? installments,
      int levels = 1,
    }) => FeeDraftRules.firstProblem(
      name: name,
      totalCents: total,
      installments:
          installments ??
          [
            DraftInstallment(day: DateTime(2026, 9, 1), cents: 8000),
            DraftInstallment(day: DateTime(2027, 1, 15), cents: 8000),
            DraftInstallment(day: DateTime(2027, 4, 15), cents: 8000),
          ],
      levelCount: levels,
      yearStart: start,
      yearEnd: end,
    );

    test('un frais complet passe', () => expect(check(), isNull));

    test('nom, total, niveaux', () {
      expect(check(name: '  '), FeeDraftProblem.nameRequired);
      // Total absent : la somme fait foi (V5) ; aucune échéance : refusé.
      expect(check(total: null), isNull);
      expect(check(total: 0), FeeDraftProblem.totalRequired);
      expect(check(installments: const []), FeeDraftProblem.totalRequired);
      expect(check(levels: 0), FeeDraftProblem.levelsRequired);
    });

    test('une échéance sans date, hors de l’année, dans le désordre', () {
      expect(
        check(installments: const [DraftInstallment(cents: 24000)]),
        FeeDraftProblem.dateRequired,
      );
      expect(
        check(
          installments: [
            DraftInstallment(day: DateTime(2027, 8, 1), cents: 24000),
          ],
        ),
        FeeDraftProblem.dateOutOfYear,
      );
      expect(
        check(
          installments: [
            DraftInstallment(day: DateTime(2027, 1, 15), cents: 12000),
            DraftInstallment(day: DateTime(2026, 9, 1), cents: 12000),
          ],
        ),
        FeeDraftProblem.notOrdered,
      );
    });

    test('un montant manquant, une somme qui diffère du total (A1)', () {
      expect(
        check(
          installments: [
            DraftInstallment(day: DateTime(2026, 9, 1), cents: 24000),
            DraftInstallment(day: DateTime(2027, 1, 1)),
          ],
        ),
        FeeDraftProblem.amountRequired,
      );
      expect(
        check(
          installments: [
            DraftInstallment(day: DateTime(2026, 9, 1), cents: 10000),
            DraftInstallment(day: DateTime(2027, 1, 1), cents: 16000),
          ],
        ),
        FeeDraftProblem.sumMismatch,
      );
    });
  });
}
