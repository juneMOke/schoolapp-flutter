import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

// Échéance comme le serveur l'envoie : fin de journée UTC.
// Échéance comme le serveur la range : fin de journée UTC. Année scolaire
// 2026-2027 : janvier à juillet tombent en 2027.
String due(int month, int day) {
  final year = month < 8 ? 2027 : 2026;
  final mm = month.toString().padLeft(2, '0');
  final dd = day.toString().padLeft(2, '0');
  return '$year-$mm-${dd}T23:59:59Z';
}

// Le jour de l'école, tel que `SchoolTime.today` le rend.
final today = DateTime(2026, 9, 5);

InstallmentFacts t(int expected, int paid, String? dueAt) =>
    InstallmentFacts(expectedCents: expected, paidCents: paid, dueAt: dueAt);

void main() {
  group('statusOf', () {
    test('échue le 1er sept., rien payé, au 5 : À régler, 4 jours', () {
      final f = t(8000, 0, due(9, 1));
      expect(
        InstallmentStanding.statusOf(f, today),
        InstallmentStatus.toSettle,
      );
      expect(InstallmentStanding.daysLate(f, today), 4);
    });
    test(
      'échéance du jour : déjà À régler (comme le Recouvrement), 0 jour',
      () {
        final f = t(8000, 0, due(9, 5));
        expect(
          InstallmentStanding.statusOf(f, today),
          InstallmentStatus.toSettle,
        );
        expect(InstallmentStanding.daysLate(f, today), 0);
      },
    );
    test('échéance du lendemain : À venir', () {
      expect(
        InstallmentStanding.statusOf(t(8000, 0, due(9, 6)), today),
        InstallmentStatus.upcoming,
      );
    });
    test('seule une tranche du jour : le compte est à jour, pas en retard', () {
      expect(
        InstallmentStanding.accountOf([t(8000, 0, due(9, 5))], today),
        AccountStanding.upToDate,
      );
      expect(InstallmentStanding.isDue(t(8000, 0, due(9, 5)), today), isTrue);
    });
    test('échéance écrite yyyy-MM-dd : lue telle quelle', () {
      expect(InstallmentStanding.daysLate(t(8000, 0, '2026-09-01'), today), 4);
    });
    test('à venir mais déjà réglée : Payée', () {
      expect(
        InstallmentStanding.statusOf(t(8000, 8000, due(1, 15)), today),
        InstallmentStatus.paid,
      );
    });
    test('à venir réglée en partie : Acompte', () {
      expect(
        InstallmentStanding.statusOf(t(8000, 2000, due(10, 1)), today),
        InstallmentStatus.partial,
      );
    });
    test('échue réglée en partie : Acompte, et en retard', () {
      final f = t(8000, 2000, due(9, 1));
      expect(InstallmentStanding.statusOf(f, today), InstallmentStatus.partial);
      expect(InstallmentStanding.isLate(f, today), isTrue);
    });
    test('payé au-delà (barème baissé) : Payée, reste 0', () {
      final f = t(7000, 8000, due(9, 1));
      expect(f.remainingCents, 0);
      expect(InstallmentStanding.statusOf(f, today), InstallmentStatus.paid);
    });
    test('sans échéance : À venir', () {
      expect(
        InstallmentStanding.statusOf(t(8000, 0, null), today),
        InstallmentStatus.upcoming,
      );
    });
  });

  group('accountOf', () {
    test('une tranche échue non soldée : en retard', () {
      expect(
        InstallmentStanding.accountOf([
          t(8500000, 8500000, due(8, 20)),
          t(8000, 0, due(9, 1)),
        ], today),
        AccountStanding.late,
      );
    });
    test('rien d’échu ne reste : à jour', () {
      expect(
        InstallmentStanding.accountOf([
          t(8000, 8000, due(9, 1)),
          t(8000, 0, due(1, 15)),
        ], today),
        AccountStanding.upToDate,
      );
    });
    test('tout réglé : soldé', () {
      expect(
        InstallmentStanding.accountOf([t(8000, 8000, due(9, 1))], today),
        AccountStanding.settled,
      );
    });
    test('aucune tranche : soldé', () {
      expect(
        InstallmentStanding.accountOf(const [], today),
        AccountStanding.settled,
      );
    });
  });
}
