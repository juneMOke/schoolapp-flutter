import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_assembler.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_ledger_read_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_models.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

/// Les vecteurs V7 partagés avec le serveur (copie exacte de
/// `src/test/resources/finance/v2/fee-retroactivity-vectors.json`).
///
/// Le barème rétroactif se calcule au serveur, jamais ici. La tablette, elle,
/// relit le résultat : chaque cas entre dans la base tel qu'il redescend
/// (créances révisées, reports signés avec `revision_id`), et le compte de
/// l'élève doit montrer les montants attendus sans que le reçu d'origine
/// change. Si un cas diverge, c'est la tablette qui se corrige.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/finance/v2/fee-retroactivity-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  List<Map<String, dynamic>> list(Object? raw) =>
      (raw! as List).cast<Map<String, dynamic>>();

  late Database db;
  setUp(() async => db = await openFullOfflineDb());
  tearDown(() => db.close());

  // Par le DTO du pull, jamais par un `insert` à la main : c'est la lecture
  // du fil qui avait perdu `revisionId`.
  Future<void> allocation(
    String id,
    String payment,
    String? charge,
    int cents,
    String currency, {
    String? revision,
    String? refund,
  }) => db.insert(
    'payment_allocations',
    PaymentPullAllocationDto.fromJson({
      'id': id,
      'studentChargeId': charge,
      'feeCode': charge == null ? 'REFUND' : 'TUITION',
      'studentChargeLabel': charge ?? 'REFUND',
      'amountInCents': cents,
      'currency': currency,
      'revisionId': revision,
      'refundDueId': refund,
    }).toLocalModel(paymentId: payment).toMap(),
  );

  for (final plan in list(vectors['plans'])) {
    test(plan['name'], () async {
      final before = {for (final c in list(plan['charges'])) c['id']: c};
      final after = list(plan['after']);
      final paidAt = <String, String>{};
      final receipt = <String, Map<String, int>>{};
      var n = 0;

      for (final c in after) {
        final source = before[c['id']]!;
        await db.insert(
          'student_charges',
          StudentChargeDto.fromJson({
            'id': c['id'],
            'studentId': 's1',
            'academicYearId': 'ay',
            'feeTariffId': 'tarif-${c['id']}',
            'feeItemId': 'frais-${source['currency']}',
            'installmentRank': source['rank'],
            'feeCode': 'TUITION',
            'label': c['id'],
            'expectedAmountInCents': c['expectedInCents'],
            'amountPaidInCents': c['paidInCents'],
            'currency': source['currency'],
            'status': c['status'],
            'dueAt': source['dueDate'],
          }).toLocalModel(0).toMap(),
        );
      }
      for (final c in before.values) {
        for (final s in list(c['shares'])) {
          final payment = s['payment'] as String;
          final cents = s['amountInCents'] as int;
          paidAt[payment] = s['paidAt'] as String;
          (receipt[payment] ??= {})[c['id'] as String] = cents;
          await allocation(
            'a${n++}',
            payment,
            c['id'] as String,
            cents,
            c['currency'] as String,
          );
        }
      }
      for (final e in paidAt.entries) {
        await db.insert('payments', {
          'id': e.key,
          'client_uuid': e.key,
          'student_id': 's1',
          'paid_at': e.value,
          'sync_status': 'SYNCED',
        });
      }
      for (final m in list(plan['moves'])) {
        final payment = m['payment'] as String;
        final cents = m['amountInCents'] as int;
        final currency = m['currency'] as String;
        await allocation(
          'm${n++}',
          payment,
          m['from'] as String,
          -cents,
          currency,
          revision: 'r1',
        );
        final to = m['to'] as String?;
        await allocation(
          'm${n++}',
          payment,
          to,
          cents,
          currency,
          revision: 'r1',
          refund: to == null ? 'rd1' : null,
        );
      }

      final dao = CashierAccountDao(db);
      final rows = await dao.chargesOf('s1', 'ay');
      final shown = {
        for (final fee in CashierAccountAssembler.feesOf(rows))
          for (final i in fee.installments) i.chargeId: i,
      };
      expect(shown.keys, unorderedEquals([for (final c in after) c['id']]));
      for (final c in after) {
        final i = shown[c['id']]!;
        final expected = c['expectedInCents'] as int;
        final paid = c['paidInCents'] as int;
        expect(i.feeTariffId, 'tarif-${c['id']}');
        expect(i.expectedCents, expected, reason: '${c['id']} dû');
        expect(i.paidCents, paid, reason: '${c['id']} payé');
        expect(
          i.remainingCents == 0,
          c['status'] == 'PAID',
          reason: '${c['id']} soldée',
        );
        // Le payé du serveur est bien la somme des lignes, reports compris.
        final sum = await db.rawQuery(
          'SELECT COALESCE(SUM(amount_in_cents), 0) AS n '
          'FROM payment_allocations WHERE student_charge_id = ?',
          [c['id']],
        );
        expect(sum.single['n'], paid, reason: '${c['id']} lignes');
      }

      // Le reçu reste celui du guichet : aucun report n'y paraît.
      final lines = await dao.chargesPaidBy(paidAt.keys.toList());
      expect({
        for (final e in lines.entries)
          e.key: {for (final l in e.value) l.chargeId: l.cents},
      }, receipt);
      // Ni sur la photo que relit la correction.
      final ledger = FinanceLedgerReadDao(db);
      for (final e in receipt.entries) {
        final seen = await ledger.getAllocationsByPayment(e.key);
        expect({
          for (final a in seen) a.studentChargeId: a.amountInCents,
        }, e.value);
      }
    });
  }
}
