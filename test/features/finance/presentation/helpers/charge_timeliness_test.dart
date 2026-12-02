import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/charge_timeliness.dart';

StudentCharge _charge({
  String id = 'c1',
  double expected = 10000,
  double paid = 0,
  double pending = 0,
  String? dueAt,
  String currency = 'USD',
}) => StudentCharge(
  id: id,
  studentId: 's',
  academicYearId: 'y',
  schoolLevelId: 'l',
  schoolLevelGroupId: 'g',
  feeTariffId: 't',
  feeCode: 'MINERVAL',
  label: 'Minerval',
  expectedAmountInCents: expected,
  amountPaidInCents: paid,
  amountPaidPendingInCents: pending,
  currency: currency,
  status: StudentChargeStatus.due,
  dueAt: dueAt,
);

void main() {
  final today = DateTime(2026, 12, 2);

  group('échéance d\'une tranche (règle unique, FAC-02)', () {
    test('échéance passée et reste dû : en retard, exigible', () {
      final c = _charge(dueAt: '2026-12-01', paid: 4000);
      expect(c.timelinessOn(today), ChargeTimeliness.late);
      expect(c.exigibleCentsOn(today), 6000);
    });

    test('échéance aujourd\'hui : à venir, mais exigible', () {
      final c = _charge(dueAt: '2026-12-02');
      expect(c.timelinessOn(today), ChargeTimeliness.upcoming);
      expect(c.exigibleCentsOn(today), 10000);
    });

    test('échéance au format du serveur (fin de journée UTC) : lue au jour '
        'écrit', () {
      // `ProvisioningInstant.endOfDayUtc` : 2026-12-02T23:59:59Z. Relue comme
      // un instant, elle glisserait au lendemain à Kinshasa.
      final dueToday = _charge(dueAt: '2026-12-02T23:59:59Z');
      expect(dueToday.timelinessOn(today), ChargeTimeliness.upcoming);
      expect(dueToday.exigibleCentsOn(today), 10000);
      final dueYesterday = _charge(dueAt: '2026-12-01T23:59:59Z');
      expect(dueYesterday.timelinessOn(today), ChargeTimeliness.late);
      final dueTomorrow = _charge(dueAt: '2026-12-03T00:00:00Z');
      expect(dueTomorrow.exigibleCentsOn(today), 0);
    });

    test('échéance future ou absente : à venir, rien d\'exigible', () {
      expect(
        _charge(dueAt: '2026-12-03').timelinessOn(today),
        ChargeTimeliness.upcoming,
      );
      expect(_charge().timelinessOn(today), ChargeTimeliness.upcoming);
      expect(_charge().exigibleCentsOn(today), 0);
    });

    test('soldée, même en attente de synchro : payée', () {
      final c = _charge(dueAt: '2026-11-01', paid: 6000, pending: 4000);
      expect(c.timelinessOn(today), ChargeTimeliness.paid);
      expect(c.exigibleCentsOn(today), 0);
    });
  });

  group('exigible d\'un compte', () {
    final charges = [
      _charge(id: 'a', dueAt: '2026-11-15'),
      _charge(id: 'b', dueAt: '2026-12-02', currency: 'CDF', expected: 5000000),
      _charge(id: 'c', dueAt: '2027-01-15'),
    ];

    test('par devise, sans jamais additionner les devises', () {
      final bag = charges.exigibleBagOn(today);
      expect(
        bag.entries,
        containsAll([Money.parse(10000, 'USD'), Money.parse(5000000, 'CDF')]),
      );
      expect(bag.entries, hasLength(2));
    });

    test('préremplissage : chaque tranche échue pour son reste', () {
      expect(charges.exigibleCentsByChargeOn(today), {
        'a': 10000,
        'b': 5000000,
      });
    });

    test('un groupe est en retard dès qu\'une tranche l\'est', () {
      expect(charges.timelinessOn(today), ChargeTimeliness.late);
      expect(charges.skip(1).timelinessOn(today), ChargeTimeliness.upcoming);
    });
  });
}
