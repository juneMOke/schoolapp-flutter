import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';

import 'salaries_fixtures.dart';

void main() {
  SalarySignatureSheet? sheet(
    String month, {
    List<PayrollDisbursement> more = const [],
  }) {
    final snapshot = salariesDemo(more: more);
    return SalarySignatureSheet.of(
      SalariesView.of(snapshot, salariesToday).order(month)!,
      snapshot.disbursements,
    );
  }

  test('les agents en espèces, ou sans profil, sur leur part décidée', () {
    // m-2 et m-5 n'ont pas de profil ; m-1, m-3 et m-4 sont payés autrement.
    final august = sheet('2026-08')!;
    expect(august.amount, SalarySheetAmount.decided);
    expect(august.agents, 2);
    expect(august.isReady, isTrue);
  });

  test('un mois soldé n’a pas de feuille', () {
    expect(sheet('2026-06'), isNull);
  });

  test('la part décidée versée, la feuille porte le reste', () {
    final rest = sheet(
      '2026-08',
      more: [
        paid('m-2', '2026-08', 28680, id: 'x1'),
        paid('m-5', '2026-08', 60000000, id: 'x2', currency: 'CDF'),
      ],
    )!;
    expect(rest.amount, SalarySheetAmount.remaining);
    expect(rest.agents, 1);
  });

  test('un versement du mois dans la file la ferme, tout mode confondu', () {
    final waiting = sheet(
      '2026-08',
      more: [
        paid('m-3', '2026-08', 100, id: 'x', sync: RecordSyncState.pending),
      ],
    )!;
    expect(waiting.isReady, isFalse);
    expect(waiting.waiting, 1);
    // Un autre mois n'y change rien.
    expect(
      sheet(
        '2026-08',
        more: [
          paid('m-1', '2026-07', 1, id: 'y', sync: RecordSyncState.pending),
        ],
      )!.isReady,
      isTrue,
    );
  });

  test('un versement refusé se signale sans la fermer', () {
    final refused = sheet(
      '2026-08',
      more: [
        paid('m-3', '2026-08', 100, id: 'x', sync: RecordSyncState.failed),
      ],
    )!;
    expect(refused.isReady, isTrue);
    expect(refused.refused, 1);
  });
}
