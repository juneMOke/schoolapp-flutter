import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_api.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_repository_impl.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_sync_dao.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_type_dao.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';

class _Api extends Mock implements ExpenseSyncApi {}

class _Ids implements IdGenerator {
  int _n = 0;
  @override
  String newId() => 'id-${_n++}';
}

class _NoRates implements ExchangeRateReader {
  @override
  Future<List<ExchangeRate>> forCurrentSchool() async => const [];
}

/// Un paiement que le serveur refuse pour de bon n'a pas eu lieu : la
/// tablette doit le dire aussi, sinon l'argent reste compté comme sorti.
void main() {
  late Database db;
  late _Api api;
  late ExpenseRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  Future<void> seed(String type) async {
    await db.insert('ref_expense_types', {
      'id': 't',
      'school_id': 'school-1',
      'code': type,
      'label': type,
      'short_label': type,
      'icon': 'bolt',
      'color': '#000000',
      'soft_color': '#FFFFFF',
      'default_currency': 'USD',
    });
    await db.insert(
      'expenses',
      ExpenseLocalModel(
        id: 'e-1',
        schoolId: 'school-1',
        typeId: 't',
        title: 'Groupe électrogène',
        amountInCents: 5000,
        currency: 'USD',
        status: 'APPROVED',
        fundingSource: 'BANK',
        expenseDate: '2026-09-03',
        clientUpdatedAt: '2026-09-03T09:00:00.000Z',
        serverUpdatedAt: '2026-09-03T09:00:01.000Z',
        syncStatus: ExpenseSyncState.synced.dbValue,
      ).toMap(),
    );
  }

  setUp(() async {
    db = await openFullOfflineDb();
    addTearDown(db.close);
    api = _Api();
    repository = ExpenseRepositoryImpl(
      reader: ExpenseReadDao(db),
      writer: ExpenseWriteDao(db),
      types: ExpenseTypeDao(db),
      messages: ExpenseMessageDao(db),
      currentUser: CurrentUserContext()..set('u-1', schoolId: 'school-1'),
      ids: _Ids(),
      rates: _NoRates(),
      schoolYearStart: () async => DateTime(2026, 9),
      now: () => DateTime.utc(2026, 9, 4, 8),
    );
  });

  Future<Map<String, Object?>> row() async =>
      (await db.query('expenses')).single;

  Future<bool> pay(ExpenseFundingSource source) async {
    final expense = (await ExpenseReadDao(db).find('e-1'))!.toEntity()!;
    final result = await repository.applyGesture(
      expense,
      ExpenseGesture.pay,
      payment: ExpensePaymentChoice(source: source),
    );
    return result.isRight();
  }

  Future<void> refuse() async {
    when(() => api.payExpense(any(), any(), any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        response: Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 422,
          data: {'detailCode': 'BANK_DEPOSIT_REQUIRES_CASH'},
        ),
      ),
    );
    final entry = (await OutboxDao(db).pendingAll()).single;
    final result = await ExpenseGestureOutboxHandler(
      api: api,
      dao: ExpenseSyncDao(db),
      messages: ExpenseMessageDao(db),
      currentUser: CurrentUserContext()..set('u-1', schoolId: 'school-1'),
      extras: const {},
      now: () => 42,
    ).dispatch(entry);
    expect(result.outcome, OutboxDispatchOutcome.failed);
  }

  test('refusé : la dépense redevient « à payer », sa source aussi', () async {
    await seed('ELECTRICITY');
    expect(await pay(ExpenseFundingSource.cash), isTrue);
    expect((await row())['status'], 'PAID');
    expect((await row())['funding_source'], 'CASH');

    await refuse();

    final after = await row();
    expect(after['status'], 'APPROVED');
    expect(after['paid_on'], isNull);
    expect(after['funding_source'], 'BANK');
    expect(after['sync_status'], ExpenseSyncState.rejected.dbValue);
  });

  test('un pull passé entre-temps garde l’état du serveur', () async {
    await seed('ELECTRICITY');
    await pay(ExpenseFundingSource.cash);
    await db.update('expenses', {
      'status': 'REFUSED',
      'server_updated_at': '2026-09-04T07:00:00.000Z',
    });

    await refuse();

    expect((await row())['status'], 'REFUSED');
    expect((await row())['funding_source'], 'BANK');
  });

  test('un dépôt en banque ne se paie qu’en espèces', () async {
    await seed('BANK_DEPOSIT');
    expect(await pay(ExpenseFundingSource.bank), isFalse);
    expect((await row())['status'], 'APPROVED');
    expect(await OutboxDao(db).pendingAll(), isEmpty);
    expect(await pay(ExpenseFundingSource.cash), isTrue);
  });
}
