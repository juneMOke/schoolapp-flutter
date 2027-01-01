import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/referential_pull_models.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_delta_columns.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_gesture_columns.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_local_model.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_delta_dto.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';

Map<String, Object?> _wire([Map<String, Object?> extra = const {}]) => {
  'id': 'e1',
  'typeId': 't1',
  'title': 'Facture SNEL',
  'amountInCents': 100,
  'currency': 'CDF',
  'status': 'PENDING',
  'expenseDate': '2026-09-10',
  'clientUpdatedAt': '2026-09-10T08:00:00Z',
  ...extra,
};

void main() {
  test('le delta v2 descend dépôt, bon, motif, auto-approbation et pièces', () {
    final delta = ExpenseDeltaDto.tryParse(
      _wire({
        'submittedAt': '2026-09-10T08:00:00Z',
        'disbursementSlipNumber': 'BS-2026-0287',
        'insufficientFundsReason': 'Compté demain',
        'selfApproved': true,
        'attachments': [
          {'id': 'a1', 'kind': 'INVOICE', 'contentType': 'image/jpeg'},
          {'id': 'a2', 'kind': 'INCONNUE', 'contentType': 'image/jpeg'},
          'illisible',
        ],
      }),
    )!;
    final expense = ExpenseLocalModel.fromMap(
      ExpenseDeltaColumns.newRow(delta, schoolId: 's', nowMs: 1),
    ).toEntity()!;

    expect(expense.submittedAt, DateTime.utc(2026, 9, 10, 8));
    expect(expense.slipNumber, 'BS-2026-0287');
    expect(expense.insufficientFundsReason, 'Compté demain');
    expect(expense.selfApproved, isTrue);
    expect(expense.attachments.single.kind, ExpenseAttachmentKind.invoice);
  });

  test('un serveur d’avant la v2 n’efface ni le dépôt, ni le bon, ni les '
      'pièces', () {
    final columns = ExpenseDeltaColumns.server(
      ExpenseDeltaDto.tryParse(_wire())!,
    );
    expect(columns.keys, isNot(contains('submitted_at')));
    expect(columns.keys, isNot(contains('disbursement_slip_number')));
    expect(columns.keys, isNot(contains('attachments')));
  });

  test('le retour en attente fait repartir l’attente, une relance non', () {
    final at = DateTime.utc(2026, 9, 12, 9);
    Map<String, Object?> of(ExpenseGesture gesture) =>
        ExpenseGestureColumns.of(gesture, actorId: 'u', actorName: 'U', at: at);
    expect(of(ExpenseGesture.resubmit)['submitted_at'], at.toIso8601String());
    expect(of(ExpenseGesture.reopen)['submitted_at'], at.toIso8601String());
    expect(of(ExpenseGesture.remind), isEmpty);
  });

  test('le jour du paiement est celui de l’école, pas celui de l’UTC', () {
    final columns = ExpenseGestureColumns.of(
      ExpenseGesture.pay,
      actorId: 'u',
      actorName: 'U',
      at: DateTime.utc(2026, 8, 31, 23, 30),
    );
    expect(columns['paid_on'], '2026-09-01');
  });

  test('le type porte sa famille ; un serveur v1 n’en porte pas', () {
    const base = {'id': 't1', 'code': 'DIVERS', 'label': 'Divers'};
    final v2 = RefExpenseTypeDto.tryParse({
      ...base,
      'familyCode': 'ACTIVITIES',
      'familyLabel': 'Activités et charges diverses',
      'familyShortLabel': 'Activités & divers',
      'familyAccounts': '65',
      'familySortOrder': 2,
    })!;
    expect(v2.familyCode, 'ACTIVITIES');
    expect(v2.familyAccounts, '65');
    expect(v2.familySortOrder, 2);
    expect(RefExpenseTypeDto.tryParse(base)!.familyCode, isNull);
  });
}
