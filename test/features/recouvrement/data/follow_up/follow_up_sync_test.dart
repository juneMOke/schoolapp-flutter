import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_outbox_handlers.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_sync_support.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_dto.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_gestures.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';
import 'follow_up_test_support.dart';

/// L'envoi et la descente du suivi : un geste attend l'inscription, un refus
/// défait la ligne, un geste battu ramène la version du serveur.
void main() {
  late Database db;
  late MockFollowUpApi api;
  late OutboxDependencyState dependency;
  late RecoveryMarkOutboxHandler marks;
  late PaymentPromiseOutboxHandler promises;

  const question = RecoveryMarkQuestion(
    feeCodes: ['TUITION'],
    rule: RecoveryRuleKind.fullySettled,
  );
  final cursorKey = '$kRecoveryMarksResource@$kSchool@$kYear';

  setUpAll(() {
    registerFallbackValue(
      const RecoveryMarkGesture(
        markId: 'm',
        studentId: 's',
        academicYearId: 'y',
        kind: RecoveryMarkGestureKind.mark,
        recordedAt: '',
      ),
    );
    registerFallbackValue(
      const PaymentPromiseGesture(
        id: 'p',
        studentId: 's',
        academicYearId: 'y',
        kind: PaymentPromiseGestureKind.set,
        recordedAt: '',
      ),
    );
  });

  setUp(() async {
    db = await openFullOfflineDb();
    api = MockFollowUpApi();
    dependency = OutboxDependencyState.ready;
    final user = CurrentUserContext()..set(kAuthor, schoolId: kSchool);
    marks = RecoveryMarkOutboxHandler(
      dao: RecoveryMarkDao(db),
      api: api,
      dependency: (_, _) async => dependency,
      bus: RecoveryFollowUpChangeBus(),
      currentUser: user,
      extras: const {},
      now: () => kNowMs,
    );
    promises = PaymentPromiseOutboxHandler(
      dao: PaymentPromiseDao(db),
      api: api,
      dependency: (_, _) async => dependency,
      bus: RecoveryFollowUpChangeBus(),
      currentUser: user,
      extras: const {},
      now: () => kNowMs,
    );
  });
  tearDown(() => db.close());

  Future<OutboxDispatchResult> dispatchOnly(OutboxSyncHandler handler) async =>
      handler.dispatch((await OutboxDao(db).pendingAll()).single);

  Future<RecoveryMark?> mark() async => (await RecoveryMarkDao(
    db,
  ).forYear(schoolId: kSchool, academicYearId: kYear)).firstOrNull;

  void answers(FollowUpGestureStatus status, {String? code, bool? cancelled}) {
    final result = FollowUpGestureResult(
      id: 'x',
      status: status,
      code: code,
      cancelled: cancelled,
    );
    when(() => api.pushMark(any(), any())).thenAnswer((_) async => result);
    when(() => api.pushPromise(any(), any())).thenAnswer((_) async => result);
  }

  Future<void> seedCursor() =>
      SyncMetaDao(db).setCursor(cursorKey, cursor: 'c-1', syncedAt: 1);

  test('élève pas encore accusé : le geste attend, sans appel', () async {
    await followUpRepository(
      db,
    ).mark([kStudent], academicYearId: kYear, question: question);
    dependency = OutboxDependencyState.waiting;

    final result = await dispatchOnly(marks);

    expect(result.outcome, OutboxDispatchOutcome.blocked);
    verifyNever(() => api.pushMark(any(), any()));
  });

  test('APPLIED : la ligne est celle du serveur, curseur intact', () async {
    await followUpRepository(
      db,
    ).mark([kStudent], academicYearId: kYear, question: question);
    await seedCursor();
    answers(FollowUpGestureStatus.applied);

    final result = await dispatchOnly(marks);

    expect(result.outcome, OutboxDispatchOutcome.acked);
    expect((await mark())!.syncState, RecordSyncState.synced);
    expect(await SyncMetaDao(db).getCursor(cursorKey), 'c-1');
    final sent = verify(() => api.pushMark(any(), captureAny())).captured;
    expect((sent.single as RecoveryMarkGesture).toLine(), {
      'markId': 'af07b7ce-c08d-568b-81b5-fdcc2bfb57b9',
      'studentId': kStudent,
      'academicYearId': kYear,
      'gesture': 'MARK',
      'feeCodes': ['TUITION'],
      'rule': 'FULLY_SETTLED',
      'thresholdInCents': null,
      'thresholdCurrency': null,
      'recordedAt': '2026-12-09T08:00:00.000Z',
    });
  });

  test('REJECTED sur une marque jamais accusée : elle disparaît, '
      'l\'entrée passe en erreur', () async {
    await followUpRepository(
      db,
    ).mark([kStudent], academicYearId: kYear, question: question);
    answers(FollowUpGestureStatus.rejected, code: 'NOT_BILLED');

    final result = await dispatchOnly(marks);

    expect(result.outcome, OutboxDispatchOutcome.failed);
    expect(result.error, 'NOT_BILLED');
    expect(await mark(), isNull);
  });

  test(
    'SUPERSEDED : le flux est rembobiné pour ramener le geste gagnant',
    () async {
      await followUpRepository(
        db,
      ).mark([kStudent], academicYearId: kYear, question: question);
      await seedCursor();
      answers(FollowUpGestureStatus.superseded);

      final result = await dispatchOnly(marks);

      expect(result.outcome, OutboxDispatchOutcome.acked);
      expect(await SyncMetaDao(db).getCursor(cursorKey), isNull);
    },
  );

  test('un lot refusé en entier (422) vaut un refus du geste', () async {
    await followUpRepository(
      db,
    ).mark([kStudent], academicYearId: kYear, question: question);
    when(() => api.pushMark(any(), any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 422,
          data: {'detailCode': 'TOO_MANY_LINES'},
        ),
      ),
    );

    final result = await dispatchOnly(marks);

    expect(result.outcome, OutboxDispatchOutcome.failed);
    expect(await mark(), isNull);
  });

  test('SET appliqué mais annulé (un autre poste a promis plus tard) : '
      'rembobiné', () async {
    await followUpRepository(db).promise(
      studentId: kStudent,
      academicYearId: kYear,
      promisedFor: DateTime(2026, 12, 15),
    );
    const key = '$kPaymentPromisesResource@$kSchool@$kYear';
    await SyncMetaDao(db).setCursor(key, cursor: 'c-1', syncedAt: 1);
    answers(FollowUpGestureStatus.applied, cancelled: true);

    final result = await dispatchOnly(promises);

    expect(result.outcome, OutboxDispatchOutcome.acked);
    expect(await SyncMetaDao(db).getCursor(key), isNull);
  });

  group('descente', () {
    RecoveryMarkDeltaDto delta({String? liftedAt}) => RecoveryMarkDeltaDto({
      'id': 'af07b7ce-c08d-568b-81b5-fdcc2bfb57b9',
      'studentId': kStudent,
      'academicYearId': kYear,
      'feeCodes': ['TUITION', 'TRANSPORT'],
      'rule': 'EXIGIBLE_SETTLED',
      'markedAt': '2026-12-08T09:00:00Z',
      'markedBy': 'Mme Kabila',
      'liftedAt': liftedAt,
      'recordedAt': '2026-12-08T09:00:00Z',
    });

    test('une ligne en attente n\'est pas écrasée par le flux', () async {
      await followUpRepository(
        db,
      ).mark([kStudent], academicYearId: kYear, question: question);

      final written = await RecoveryMarkDao(
        db,
      ).applyPulled([delta()], schoolId: kSchool, nowMs: 1);

      expect(written, 0);
      expect((await mark())!.question, question);
    });

    test('une ligne accusée prend la version du serveur', () async {
      await RecoveryMarkDao(
        db,
      ).applyPulled([delta()], schoolId: kSchool, nowMs: 1);
      final m = (await mark())!;
      expect(m.question!.feeCodes, ['TUITION', 'TRANSPORT']);
      expect(m.question!.rule, RecoveryRuleKind.exigibleSettled);
      expect(m.markedBy, 'Mme Kabila');

      await RecoveryMarkDao(db).applyPulled(
        [delta(liftedAt: '2026-12-09T07:00:00Z')],
        schoolId: kSchool,
        nowMs: 2,
      );
      expect((await mark())!.lifted, isTrue);
    });

    test('promesse : montant, annulation par le serveur', () async {
      await PaymentPromiseDao(db).applyPulled(
        [
          const PaymentPromiseDeltaDto({
            'id': 'p-1',
            'studentId': kStudent,
            'academicYearId': kYear,
            'promisedFor': '2026-12-15',
            'amount': {'amountInCents': 5000, 'currency': 'USD'},
            'recordedAt': '2026-12-08T09:00:00Z',
            'cancelledAt': '2026-12-09T07:00:00Z',
            'cancelReason': 'SUPERSEDED',
          }),
        ],
        schoolId: kSchool,
        nowMs: 1,
      );
      final p = (await PaymentPromiseDao(
        db,
      ).forYear(schoolId: kSchool, academicYearId: kYear)).single;
      expect(p.amount!.amountInCents, 5000);
      expect(p.cancelReason, PaymentPromise.supersededReason);
      expect(p.live, isFalse);
    });
  });

  test('une page du flux se lit ligne à ligne', () {
    final page = RecoveryMarkPageDto.fromJson({
      'items': [
        {'id': 'm', 'studentId': 's', 'academicYearId': 'y', 'recordedAt': 'r'},
        {'id': 'sans élève'},
      ],
      'hasMore': false,
      'serverTime': '2026-12-09T08:00:00Z',
    });
    expect(page.items, hasLength(1));
    expect(page, isA<KeysetPageDto<RecoveryMarkDeltaDto>>());
  });
}
