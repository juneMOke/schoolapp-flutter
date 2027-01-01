import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_batch.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';

import 'salaries_fixtures.dart';

void main() {
  SalariesView view() => SalariesView.of(salariesDemo(), salariesToday);

  test('un ordre par livre, son état dérivé', () {
    expect(
      {for (final o in view().orders) o.reference: o.status},
      {
        'OP-202609': SalaryOrderStatus.awaitingHr,
        'OP-202608': SalaryOrderStatus.ongoing,
        'OP-202607': SalaryOrderStatus.ongoing,
        'OP-202606': SalaryOrderStatus.paid,
      },
    );
  });

  test('un ordre en attente ne doit rien', () {
    final waiting = view().orders.first;
    expect(waiting.net, isNotEmpty);
    expect(waiting.remaining, isEmpty);
    expect(waiting.isOpen, isFalse);
  });

  test('la somme des restes par compteur est le reste de l’ordre, différé '
      'compris, par devise', () {
    final order = view().order('2026-08')!;
    final sums = <String, int>{};
    for (final status in PayrollSettlementStatus.values) {
      for (final agent in order.withStatus(status)) {
        sums[agent.currency] =
            (sums[agent.currency] ?? 0) + agent.remainingInCents;
      }
    }
    expect(order.remaining, sums);
    expect(order.remaining['USD'], 29730 + 47800 + 39730 + 35660 - 17135);
    expect(order.remaining['CDF'], 60000000);
  });

  test('un agent dû sur deux mois ne compte qu’une fois', () {
    // Août : cinq agents ; juillet : m-2, déjà dû en août.
    expect(view().unsettledAgents, 5);
    expect(view().oldestOpenMonth, '2026-07');
    expect(view().priorityCount, 1);
  });

  test('l’arriéré prioritaire vient en tête', () {
    final order = view().order('2026-07')!;
    expect(order.agents.first.id, 'm-2');
    expect(order.agents.first.prioritized, isTrue);
  });

  test('les parts par mode font 100', () {
    final shares = view().order('2026-08')!.sharesIn('USD');
    expect(shares.values.fold(0, (a, b) => a + b), 100);
  });

  test('une ligne figée avant la v2 est soldée, pas une dette', () {
    final snapshot = salariesDemo(
      lines: {
        '2026-08': [line('m-1', '2026-08', 30000, version: 1)],
      },
    );
    final order = SalariesView.of(snapshot, salariesToday).order('2026-08')!;
    expect(order.status, SalaryOrderStatus.paid);
  });

  group('lot', () {
    test('jamais en espèces', () {
      final order = view().order('2026-08')!;
      expect(SalaryBatch.of(order, PayoutMode.cash).count, 0);
    });

    test('verse la part décidée du mois, jamais le différé', () {
      final batch = SalaryBatch.of(
        view().order('2026-08')!,
        PayoutMode.mobileMoney,
      );
      expect(batch.ready.map((a) => a.id), ['m-1']);
      expect(batch.amounts, {'USD': 17838 - 7135});
      // Sans numéro ni opérateur : hors du lot, mais nommé.
      expect(batch.incomplete.map((a) => a.id), ['m-4']);
    });

    test('même référence, même lot, un versement par agent', () {
      final drafts = SalaryBatch.of(
        view().order('2026-08')!,
        PayoutMode.bank,
      ).drafts(reference: 'VIR-2608', batchId: 'b-1');
      expect(drafts.single.staffMemberId, 'm-3');
      expect(drafts.single.reference, 'VIR-2608');
      expect(drafts.single.batchId, 'b-1');
      expect(drafts.single.bankName, 'TMB');
    });

    test('une référence compte six caractères', () {
      expect(SalaryBatch.isReference(' 12345 '), isFalse);
      expect(SalaryBatch.isReference('123456'), isTrue);
    });
  });

  group('journal', () {
    test('versements et avances vivants, le plus récent d’abord', () {
      final flows = view().flows;
      expect(flows, hasLength(6));
      expect(flows.first.day, salariesToday);
      expect(flows.last.disbursement?.month, '2026-06');
    });

    test('un versement refusé n’est pas une sortie', () {
      final snapshot = salariesDemo(
        more: [paid('m-3', '2026-08', 100, sync: RecordSyncState.failed)],
      );
      expect(SalaryFlow.of(snapshot), hasLength(6));
    });

    test('le jour est celui de l’école : 23 h 30 UTC, c’est demain', () {
      final flow = SalaryFlow.salary(
        paid('m-1', '2026-08', 100, at: '2026-09-04T23:30:00Z'),
      );
      expect(flow.day, DateTime(2026, 9, 5));
    });

    test('la caisse du jour : salaires et avances en espèces', () {
      expect(SalaryFlow.totalsOf(view().cashToday()), {'USD': 13000});
      expect(SalaryFlow.totalsOf(view().cashToday(SalaryFlowKind.advance)), {
        'USD': 3000,
      });
    });

    test('période, nature et recherche sans accent', () {
      List<SalaryFlow> ask(SalariesQuestion q) => view().inPeriod(
        q,
        yearStart: null,
        nameOf: (id) => salariesDemo().member(id)!.fullName,
      );
      expect(ask(const SalariesQuestion()), hasLength(2));
      expect(
        ask(const SalariesQuestion(kind: SalaryFlowKind.advance)),
        hasLength(1),
      );
      expect(ask(const SalariesQuestion(search: 'NGOYI')), hasLength(1));
    });
  });

  group('rapprochement', () {
    test('brut − avances − autres retenues = net', () {
      final july = view().reconciliations.firstWhere(
        (r) => r.order.month == '2026-07',
      );
      expect(july.advancesInCents, 5000);
      expect(july.otherDeductionsInCents, 1200);
      expect(july.hasGap, isFalse);
      expect(july.remainingInCents, 29730);
      expect(july.isReconciled, isFalse);
    });

    test('un relevé par devise', () {
      final august = view().reconciliations.where(
        (r) => r.order.month == '2026-08',
      );
      expect(august.map((r) => r.currency), ['USD', 'CDF']);
    });

    test('un mois tout versé est rapproché', () {
      final june = view().reconciliations.last;
      expect(june.order.month, '2026-06');
      expect(june.isReconciled, isTrue);
    });
  });

  test('une avance suit ses retenues', () {
    final flow = view().advances.firstWhere((a) => a.advance.id == 'a-1');
    expect(flow.withheldMonths, ['2026-07']);
  });
}
