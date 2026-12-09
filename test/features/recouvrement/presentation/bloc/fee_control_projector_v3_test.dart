import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_fee_charge_aggregate.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_recovery_line.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_projector.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/contracts/fee_control_contracts.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_summary.dart';

EnrollmentSummary _summary(String id) => EnrollmentSummary(
  enrollmentId: 'enr-$id',
  enrollmentCode: 'code-$id',
  status: 'COMPLETED',
  syncState: SyncState.synced,
  student: StudentSummary(
    id: id,
    firstName: 'Prénom$id',
    lastName: 'NOM$id',
    surname: 'Post$id',
    dateOfBirth: '2010-01-01',
    gender: Gender.male,
  ),
);

/// Une ligne : [positions] = (devise, dû, payé, échu restant).
LocalRecoveryLine _line(String id, List<(String, int, int, int)> positions) =>
    LocalRecoveryLine(
      schoolLevelId: 'l1',
      studentId: id,
      charges: [
        for (final (currency, expected, paid, exigible) in positions)
          RecoveryChargePosition(
            feeCode: 'TUITION',
            position: FeeChargePosition(
              currency: currency,
              expectedInCents: expected,
              paidMirrorInCents: paid,
              paidPendingInCents: 0,
              exigibleInCents: exigible,
            ),
          ),
      ],
    );

/// Le segment « À jour » (Recouvrement v3) : la règle EXIGIBLE_SETTLED,
/// qui recoupe les trois catégories de paiement.
void main() {
  final lines = [
    // Rien payé, mais rien d'échu : à jour.
    _line('a', [('USD', 10000, 0, 0)]),
    // Payé en partie, une tranche échue reste : pas à jour.
    _line('b', [('USD', 10000, 3000, 2000)]),
    // Soldé : à jour.
    _line('c', [('USD', 10000, 10000, 0)]),
    // Mixte, l'échu reste en francs seulement : pas à jour.
    _line('d', [('CDF', 1400000, 0, 1400000), ('USD', 5000, 5000, 0)]),
  ];
  final summaries = [
    for (final id in ['a', 'b', 'c', 'd']) _summary(id),
  ];

  FeeControlJoin join(FeeControlPaymentFilter filter) =>
      FeeControlProjector.join(
        summaries: summaries,
        lines: lines,
        filter: filter,
      );

  test('retient les élèves sans échu, toutes situations de paiement', () {
    final ids = join(
      FeeControlPaymentFilter.upToDate,
    ).filtered.map((r) => r.studentId).toSet();

    expect(ids, {'a', 'c'});
  });

  test('le compteur « À jour » ne gonfle pas le total', () {
    final breakdown = join(FeeControlPaymentFilter.all).breakdown;

    expect(breakdown.upToDate, 2);
    expect(breakdown.total, 4);
  });

  test("l'échu de la ligne garde chaque devise, zéro compris", () {
    final row = join(
      FeeControlPaymentFilter.all,
    ).charged.firstWhere((r) => r.studentId == 'd');

    expect(
      {for (final m in row.exigible.entries) m.currency: m.amountInCents},
      {'CDF': 1400000, 'USD': 0},
    );
  });
}
