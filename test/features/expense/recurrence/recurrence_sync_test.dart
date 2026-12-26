import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_sync_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_type_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_recurrence_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_api.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_policy.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_gesture_access.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

class _Api extends Mock implements ExpenseSyncApi {}

class _Ids implements IdGenerator {
  int _next = 0;
  @override
  String newId() => 'id-${++_next}';
}

class _Rates implements ExchangeRateReader {
  @override
  Future<List<ExchangeRate>> forCurrentSchool() async => const [];
}

Map<String, Object?> _wire({
  Map<String, Object?>? recurrence,
  bool carries = true,
  String? recurrenceId = 's-1',
  String title = 'Loyer',
}) => {
  'id': 'o-1',
  'expenseNumber': 'DEP-1',
  'typeId': 't',
  'title': title,
  'amountInCents': 100,
  'currency': 'USD',
  'status': 'PAID',
  'expenseDate': '2026-10-05',
  'clientUpdatedAt': '2026-10-05T08:00:00Z',
  if (carries) ...{
    'recurrenceId': recurrenceId,
    'recurrenceDueDate': recurrenceId == null ? null : '2026-10-05',
    'recurrence': recurrence,
  },
};

const _series = {
  'id': 's-1',
  'frequency': 'MONTHLY',
  'nextDueDate': '2026-11-05',
  'lastExpenseId': 'o-1',
  'stoppedAt': null,
};

void main() {
  late Database db;
  late _Api api;
  late CurrentUserContext user;
  late ExpenseRepositoryImpl repository;
  late ExpenseRecurrenceRepositoryImpl recurrences;
  late ExpenseGestureOutboxHandler handler;
  final now = DateTime.utc(2026, 11, 2, 9);

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() async {
    db = await openFullOfflineDb();
    api = _Api();
    user = CurrentUserContext()..set('u-1', schoolId: 'school-1');
    final ids = _Ids();
    repository = ExpenseRepositoryImpl(
      reader: ExpenseReadDao(db),
      writer: ExpenseWriteDao(db),
      types: ExpenseTypeDao(db),
      messages: ExpenseMessageDao(db),
      currentUser: user,
      ids: ids,
      rates: _Rates(),
      schoolYearStart: () async => null,
      now: () => now,
    );
    recurrences = ExpenseRecurrenceRepositoryImpl(
      reader: ExpenseReadDao(db),
      messages: ExpenseMessageDao(db),
      currentUser: user,
      ids: ids,
      now: () => now,
    );
    handler = ExpenseGestureOutboxHandler(
      api: api,
      dao: ExpenseSyncDao(db),
      messages: ExpenseMessageDao(db),
      currentUser: user,
      extras: const {},
      now: () => 1,
    );
  });
  tearDown(() => db.close());

  Future<void> pull(Map<String, Object?> wire) =>
      ExpenseSyncDao(db).applyPulled(
        [ExpenseDeltaDto.tryParse(wire)!],
        schoolId: 'school-1',
        nowMs: 1,
      );
  Future<Expense> read(String id) async =>
      (await repository.find(id)).fold((f) => fail('$f'), (e) => e!);
  Future<Map<String, dynamic>> sent() async {
    final rows = await db.query(
      'outbox',
      orderBy: 'created_at DESC, rowid DESC',
    );
    return jsonDecode(rows.first['payload']! as String) as Map<String, dynamic>;
  }

  Future<OutboxEntry> entry() async => OutboxEntry.fromMap(
    (await db.query('outbox', orderBy: 'rowid DESC', limit: 1)).single,
  );

  ExpenseDraft draft({
    String? id,
    ExpenseRecurrenceFrequency? frequency,
    String? recurrenceId,
    String title = 'Loyer',
  }) => ExpenseDraft(
    id: id,
    typeId: 't',
    title: title,
    amountInCents: 100,
    currency: 'USD',
    expenseDate: DateTime(2026, 11, 2),
    recurrenceFrequency: frequency,
    recurrenceId: recurrenceId,
    recurrenceDueDate: recurrenceId == null ? null : DateTime(2026, 11, 5),
  );

  test('la case part avec la dépense, et une correction la garde', () async {
    final saved = (await repository.save(
      draft(frequency: ExpenseRecurrenceFrequency.monthly),
    )).fold((f) => fail('$f'), (e) => e);
    expect((await sent())['expense']['recurrenceFrequency'], 'MONTHLY');
    expect(saved.recurrenceWanted, ExpenseRecurrenceFrequency.monthly);
    await repository.save(
      draft(id: saved.id, frequency: saved.recurrenceWanted, title: 'Loyer 2'),
    );
    expect((await sent())['expense']['recurrenceFrequency'], 'MONTHLY');
  });

  test('sans récurrence, rien ne change sur le fil', () async {
    await repository.save(draft());
    final expense = (await sent())['expense'] as Map<String, dynamic>;
    expect(expense.keys.where((k) => k.startsWith('recurrence')), isEmpty);
  });

  test(
    'préparer porte la série et son échéance, jusqu’à la création',
    () async {
      final saved = (await repository.save(
        draft(recurrenceId: 's-1'),
      )).fold((f) => fail('$f'), (e) => e);
      expect((await sent())['expense']['recurrenceId'], 's-1');
      expect((await sent())['expense']['recurrenceDueDate'], '2026-11-05');
      // Corrigée avant l'envoi, elle le garde.
      await repository.save(draft(id: saved.id, title: 'Loyer 2'));
      expect((await sent())['expense']['recurrenceId'], 's-1');
    },
  );

  test('la descente lit la série ; un serveur muet n’efface rien', () async {
    await pull(_wire(recurrence: _series));
    var origin = await read('o-1');
    expect(origin.recurrence!.nextDueDate, DateTime(2026, 11, 5));
    await pull(_wire(carries: false, title: 'Loyer bis'));
    origin = await read('o-1');
    expect(origin.title, 'Loyer bis');
    expect(origin.recurrenceId, 's-1');
    // Sortie de la série par le serveur : `null` explicite.
    await pull(_wire(recurrenceId: null));
    expect((await read('o-1')).recurrenceId, isNull);
  });

  test('sauter tient malgré une descente, puis rend la main', () async {
    await pull(_wire(recurrence: _series));
    final origin = await read('o-1');
    final done = await recurrences.skip(
      origin,
      dueDate: DateTime(2026, 11, 5),
      note: 'Sautée',
    );
    expect(done.isRight(), isTrue);
    await pull(_wire(recurrence: _series));
    expect((await read('o-1')).recurrence!.pendingSkips, {
      DateTime(2026, 11, 5),
    });
    when(() => api.skipRecurrenceDue(any(), any(), any())).thenAnswer(
      (_) async => ExpenseSyncResponseDto(
        expense: ExpenseDeltaDto.tryParse(
          _wire(recurrence: {..._series, 'nextDueDate': '2026-12-05'}),
        )!,
        lwwOutcome: 'APPLIED',
      ),
    );
    final result = await handler.dispatch(await entry());
    expect(result.outcome, OutboxDispatchOutcome.acked);
    final body =
        verify(
              () => api.skipRecurrenceDue(any(), 'o-1', captureAny()),
            ).captured.single
            as Map<String, dynamic>;
    expect(body['dueDate'], '2026-11-05');
    expect((body['message'] as Map)['body'], 'Sautée');
    final settled = (await read('o-1')).recurrence!;
    expect(settled.pendingSkips, isEmpty);
    expect(settled.nextDueDate, DateTime(2026, 12, 5));
  });

  test(
    'arrêt refusé : la série revient, la dépense n’est pas « à corriger »',
    () async {
      await pull(_wire(recurrence: _series));
      await recurrences.stop(await read('o-1'), note: 'Arrêtée');
      expect((await read('o-1')).recurrence!.isStopped, isTrue);
      // Deux fois : la seconde n'a plus d'objet.
      expect(
        (await recurrences.stop(await read('o-1'), note: '')).isLeft(),
        isTrue,
      );
      final request = RequestOptions(path: '/');
      when(() => api.stopRecurrence(any(), any(), any())).thenThrow(
        DioException(
          requestOptions: request,
          response: Response(
            requestOptions: request,
            statusCode: 422,
            data: {'detailCode': 'RECURRENCE_UNKNOWN'},
          ),
        ),
      );
      final result = await handler.dispatch(await entry());
      expect(result.outcome, OutboxDispatchOutcome.failed);
      final origin = await read('o-1');
      expect(origin.recurrence!.isStopped, isFalse);
      expect(origin.isRejected, isFalse);
    },
  );

  test('arrêter s’ouvre à qui décide, sauter à qui saisit', () {
    expect(expenseGestureAccess(ExpenseGesture.stopRecurrence).requires, [
      Perm.expenseWrite,
      Perm.expenseDecide,
    ]);
    expect(expenseGestureAccess(ExpenseGesture.skipDue).requires, [
      Perm.expenseWrite,
    ]);
  });

  group('hors de l’ordre du circuit', () {
    test(
      'un saut en attente ne retient pas un paiement, ni l’inverse',
      () async {
        await pull(_wire(recurrence: _series));
        final messages = ExpenseMessageDao(db);
        await recurrences.skip(
          await read('o-1'),
          dueDate: DateTime(2026, 11, 5),
          note: 'Sautée',
        );
        expect(await messages.oldestPendingId('o-1'), isNull);
        await db.insert('expense_messages', {
          'id': 'pay',
          'school_id': 'school-1',
          'expense_id': 'o-1',
          'body': '',
          'act': 'PAYMENT',
          'author_id': 'u-1',
          'created_at': '2026-11-01T08:00:00.000Z',
          'sync_status': 'PENDING_SYNC',
        });
        expect(await messages.oldestPendingId('o-1'), 'pay');
        when(() => api.skipRecurrenceDue(any(), any(), any())).thenAnswer(
          (_) async => ExpenseSyncResponseDto(
            expense: ExpenseDeltaDto.tryParse({
              ..._wire(recurrence: {..._series, 'nextDueDate': '2026-12-05'}),
              'status': 'APPROVED',
            })!,
            lwwOutcome: 'APPLIED',
          ),
        );
        final result = await handler.dispatch(await entry());
        expect(result.outcome, OutboxDispatchOutcome.acked);
        final origin = await read('o-1');
        expect(origin.recurrence!.nextDueDate, DateTime(2026, 12, 5));
        // Le paiement attend encore : le statut du serveur ne l'efface pas.
        expect(origin.isPaid, isTrue);
      },
    );

    test('un geste refusé n’emporte pas l’arrêt posé après lui', () async {
      await pull(_wire(recurrence: _series));
      await recurrences.stop(await read('o-1'), note: 'Arrêtée');
      expect(
        await ExpenseMessageDao(
          db,
        ).rejectFrom('o-1', fromCreatedAt: '2026-01-01T00:00:00.000Z'),
        0,
      );
    });

    test('deux sauts : l’accusé du premier laisse le second', () async {
      await pull(_wire(recurrence: _series));
      final origin = await read('o-1');
      for (final due in [DateTime(2026, 11, 5), DateTime(2026, 12, 5)]) {
        await recurrences.skip(origin, dueDate: due, note: 'x');
      }
      await ExpenseSyncDao(
        db,
      ).releaseRecurrence('o-1', dueDate: '2026-11-05', nowMs: 1);
      expect((await read('o-1')).recurrence!.pendingSkips, {
        DateTime(2026, 12, 5),
      });
    });
  });

  group('échéance déjà préparée ailleurs', () {
    Future<Expense> refused([
      String code = 'RECURRENCE_ALREADY_PREPARED',
    ]) async {
      final saved = (await repository.save(
        draft(recurrenceId: 's-1'),
      )).fold((f) => fail('$f'), (e) => e);
      await db.update('expenses', {
        'sync_status': 'SYNC_ERROR',
        'sync_error_code': code,
      });
      return read(saved.id);
    }

    Map<String, Object?> theirs(String status) => {
      ..._wire(),
      'id': 'their',
      'status': status,
      'recurrenceDueDate': '2026-11-05',
    };

    for (final code in ['RECURRENCE_UNKNOWN', 'RECURRENCE_NOT_ALLOWED']) {
      test('$code : corrigée, elle repart hors série', () async {
        final mine = await refused(code);
        await repository.save(draft(id: mine.id));
        final expense = (await sent())['expense'] as Map<String, dynamic>;
        expect(expense.containsKey('recurrenceId'), isFalse);
        expect((await read(mine.id)).recurrenceId, isNull);
      });
    }

    test('l’échéance encore tenue : corrigée, elle sort de la série', () async {
      final mine = await refused();
      await pull(theirs('PENDING'));
      await repository.save(draft(id: mine.id));
      expect((await read(mine.id)).recurrenceId, isNull);
    });

    test('l’échéance libérée depuis : elle garde sa place', () async {
      final mine = await refused();
      await pull(theirs('RETRACTED'));
      await repository.save(draft(id: mine.id));
      expect((await sent())['expense']['recurrenceId'], 's-1');
    });

    test('son auteur l’abandonne d’ici, sans rien envoyer', () async {
      final mine = await refused();
      expect(mine.isNeverAccepted, isTrue);
      expect(
        ExpenseGesturePolicy.offeredOn(mine, accountId: 'u-1'),
        isNot(contains(ExpenseGesture.retract)),
      );
      expect((await repository.withdraw(mine)).isRight(), isTrue);
      expect(await db.query('outbox', where: "status <> 'ACKED'"), isEmpty);
    });
  });
}
