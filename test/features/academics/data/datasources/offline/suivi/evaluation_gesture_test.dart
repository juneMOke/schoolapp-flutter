import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_evaluation_sujet_api.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_child_outbox_support.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_view_applier.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/academics_metier_pull_models.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/evaluation_row.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/suivi/evaluation_gesture_repository_impl.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../../core/offline/offline_full_test_db.dart';

class _MockApi extends Mock implements AcademicsEvaluationSujetApi {}

/// Les gestes sur une évaluation (fiche, annonce) : gardés par-dessus les
/// valeurs du serveur, jamais écrasés par une descente, rendus au refus.
void main() {
  late Database db;
  late _MockApi api;
  late AcademicsLocalDataSource academics;
  late EvaluationGestureRepositoryImpl repo;
  late OutboxDao outbox;
  late CurrentUserContext user;
  var clock = 0;

  const auth = <String, dynamic>{'requiresAuth': true};
  final start = DateTime.utc(2027, 1, 5, 9).millisecondsSinceEpoch;
  final oldDay = DateTime.utc(2027, 1, 12);
  final newDay = DateTime.utc(2027, 1, 14);

  EvaluationFiche fiche({DateTime? date, List<String> chapitres = const []}) =>
      EvaluationFiche.journaliere(
        type: TypeEvaluation.devoir,
        date: date ?? newDay,
        poids: 2,
        sousPeriodeId: 'sp-2',
        titre: 'Devoir 1',
        chapitreIds: chapitres,
      );

  EvaluationDeltaDto view([Map<String, dynamic> over = const {}]) =>
      EvaluationDeltaDto.fromJson({
        'id': 'ev-1',
        'coursId': 'c-1',
        'type': 'INTERRO',
        'date': '2027-01-12',
        'maxPoints': 10,
        'poids': 1,
        'sousPeriodeId': 'sp-1',
        'titre': 'Interrogation 1',
        'serverUpdatedAt': '2027-01-05T09:00:00Z',
        ...over,
      });

  Future<void> seed({bool brouillon = false, String status = 'SYNCED'}) async {
    await db.insert(
      'evaluation',
      EvaluationRow(
        id: 'ev-1',
        coursId: 'c-1',
        type: 'INTERRO',
        evalDate: oldDay.millisecondsSinceEpoch,
        maxPoints: 10,
        poids: 1,
        sousPeriodeId: 'sp-1',
        updatedAt: 0,
        syncStatus: status,
        titre: 'Interrogation 1',
        brouillon: brouillon,
      ).toMap(),
    );
  }

  Future<EvaluationRow> read() async =>
      (await academics.getEvaluation('ev-1'))!;

  EvaluationGestureOutboxHandler handler(
    EvaluationGesture gesture, {
    bool chapterWaits = false,
  }) => EvaluationGestureOutboxHandler(
    gesture: gesture,
    api: api,
    gestures: EvaluationGestureLocalDataSource(db),
    views: EvaluationViewApplier.on(db),
    support: EvaluationChildOutboxSupport(
      academics: academics,
      currentUser: user,
      outbox: outbox,
    ),
    requiredAuth: auth,
    chapitresAwaitingAck: (ids) async => chapterWaits && ids.isNotEmpty,
    now: () => clock,
  );

  Future<OutboxDispatchResult> dispatch(
    EvaluationGesture gesture, {
    bool chapterWaits = false,
  }) async {
    final entry = await outbox.byId(gesture.outboxId('ev-1'));
    return handler(gesture, chapterWaits: chapterWaits).dispatch(entry!);
  }

  DioException refusal(int status, String? code) => DioException(
    requestOptions: RequestOptions(),
    response: Response(
      requestOptions: RequestOptions(),
      statusCode: status,
      data: {'message': 'Refus', 'detailCode': ?code},
    ),
  );

  setUp(() async {
    db = await openFullOfflineDb();
    api = _MockApi();
    academics = AcademicsLocalDataSource(db);
    outbox = OutboxDao(db);
    user = CurrentUserContext()..set('teacher');
    clock = start;
    repo = EvaluationGestureRepositoryImpl(
      localDataSource: EvaluationGestureLocalDataSource(db),
      currentUser: user,
      now: () => clock,
    );
  });
  tearDown(() => db.close());

  test('la fiche modifiée se lit tout de suite, tout entière', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche(chapitres: ['ch-1']));

    final row = await read();
    expect(row.type, 'DEVOIR');
    expect(row.evalDate, newDay.millisecondsSinceEpoch);
    expect(row.poids, 2);
    expect(row.sousPeriodeId, 'sp-2');
    expect(row.titre, 'Devoir 1');
    expect(row.chapitreIds, ['ch-1']);
    expect(row.cadrePending, isTrue);
  });

  test('une descente n’efface pas la fiche en attente', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    await EvaluationViewApplier.on(db).apply([view()], clock);
    expect((await read()).evalDate, newDay.millisecondsSinceEpoch);
  });

  test('accusée : la réponse du serveur fait foi', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    when(() => api.replaceCadre(auth, 'ev-1', any())).thenAnswer(
      (_) async => view({
        'type': 'DEVOIR',
        'date': '2027-01-14',
        'poids': 2,
        'sousPeriodeId': 'sp-2',
        'titre': 'Devoir 1',
      }),
    );

    final result = await dispatch(EvaluationGesture.cadre);

    expect(result.outcome, OutboxDispatchOutcome.acked);
    final row = await read();
    expect(row.cadrePending, isFalse);
    expect(row.evalDate, newDay.millisecondsSinceEpoch);
    final body =
        verify(
              () => api.replaceCadre(auth, 'ev-1', captureAny()),
            ).captured.single
            as Map<String, dynamic>;
    expect(body, {
      'authorId': 'teacher',
      'clientUpdatedAt': '2027-01-05T09:00:00.000Z',
      'type': 'DEVOIR',
      'date': '2027-01-14',
      'poids': 2,
      'sousPeriodeId': 'sp-2',
      'periodeScolaireId': null,
      'titre': 'Devoir 1',
      'chapitreIds': <String>[],
    });
  });

  test('dépassée : les valeurs d’une autre tablette s’affichent', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    when(
      () => api.replaceCadre(auth, 'ev-1', any()),
    ).thenAnswer((_) async => view({'date': '2027-01-20'}));

    await dispatch(EvaluationGesture.cadre);

    final row = await read();
    expect(row.evalDate, DateTime.utc(2027, 1, 20).millisecondsSinceEpoch);
    expect(row.type, 'INTERRO');
    expect(row.cadreRejectionCode, isNull);
  });

  test('refusée : les valeurs du serveur reviennent, avec le motif', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    when(
      () => api.replaceCadre(auth, 'ev-1', any()),
    ).thenThrow(refusal(422, 'EVALUATION_LOCKED'));

    final result = await dispatch(EvaluationGesture.cadre);

    expect(result.outcome, OutboxDispatchOutcome.failed);
    final row = await read();
    expect(row.evalDate, oldDay.millisecondsSinceEpoch);
    expect(row.titre, 'Interrogation 1');
    expect(row.cadreRejectionCode, 'EVALUATION_LOCKED');

    // Le moteur a rangé le refus : « J'ai compris » l'enlève de la file.
    final id = EvaluationGesture.cadre.outboxId('ev-1');
    await outbox.markSyncError(id, 'EVALUATION_LOCKED');
    await repo.dismissRefusal('ev-1', EvaluationGesture.cadre);
    expect((await read()).cadreRejectionCode, isNull);
    expect(await outbox.errorCount(), 0);
  });

  test('« J\'ai compris » ne retire pas un geste refait depuis', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    await repo.dismissRefusal('ev-1', EvaluationGesture.cadre);
    expect(await outbox.pendingCount(), 1);
  });

  test(
    'type et période incohérents (400 sans code) : refus définitif',
    () async {
      await seed();
      await repo.saveFiche('ev-1', fiche());
      when(() => api.replaceCadre(auth, 'ev-1', any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          error: const ValidationFailure('Période incohérente'),
          response: Response(requestOptions: RequestOptions(), statusCode: 400),
        ),
      );

      final result = await dispatch(EvaluationGesture.cadre);

      expect(result.outcome, OutboxDispatchOutcome.failed);
      final row = await read();
      expect(row.cadrePending, isFalse);
      expect(row.cadreRejectionCode, EvaluationGestureCodes.rejected);
    },
  );

  test('un geste refait pendant l’envoi reste en attente', () async {
    await seed(brouillon: true);
    await repo.setAnnoncee('ev-1', annoncee: true);
    when(() => api.announce(auth, 'ev-1', any())).thenAnswer((_) async {
      // La montre a reculé : le geste reste malgré tout le plus récent.
      clock = start - 1000;
      await repo.setAnnoncee('ev-1', annoncee: false);
      return view({'brouillon': false});
    });

    await dispatch(EvaluationGesture.annonce);

    final row = await read();
    expect(row.annoncePending, isTrue);
    expect(row.brouillon, isTrue);
  });

  test('l’évaluation pas encore accusée retient le geste', () async {
    await seed(status: 'PENDING_SYNC');
    await repo.setAnnoncee('ev-1', annoncee: false);
    final result = await dispatch(EvaluationGesture.annonce);
    expect(result.outcome, OutboxDispatchOutcome.blocked);
    verifyNever(() => api.announce(any(), any(), any()));
  });

  test('un chapitre pas encore accusé retient la fiche', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche(chapitres: ['ch-1']));
    expect(
      (await dispatch(EvaluationGesture.cadre, chapterWaits: true)).outcome,
      OutboxDispatchOutcome.blocked,
    );
    when(
      () => api.replaceCadre(auth, 'ev-1', any()),
    ).thenThrow(refusal(409, 'CHAPITRE_NOT_YET_SYNCED'));
    expect(
      (await dispatch(EvaluationGesture.cadre)).outcome,
      OutboxDispatchOutcome.blocked,
    );
    expect((await read()).cadrePending, isTrue);
  });

  test('un sujet plus ancien part avant la fiche', () async {
    await seed();
    await outbox.enqueue(
      OutboxEntry(
        id: 'ACADEMICS_EVALUATION_SUJET:ev-1',
        aggregateType: 'ACADEMICS_EVALUATION_SUJET',
        aggregateId: 'ev-1',
        operation: OutboxOperation.update,
        payload: '{}',
        createdAt: start - 10,
      ),
    );
    await repo.saveFiche('ev-1', fiche());
    expect(
      (await dispatch(EvaluationGesture.cadre)).outcome,
      OutboxDispatchOutcome.blocked,
    );
  });

  test('coupure de réseau : le geste reste et se rejoue', () async {
    await seed();
    await repo.saveFiche('ev-1', fiche());
    when(
      () => api.replaceCadre(auth, 'ev-1', any()),
    ).thenThrow(DioException(requestOptions: RequestOptions()));
    expect(
      (await dispatch(EvaluationGesture.cadre)).outcome,
      OutboxDispatchOutcome.retry,
    );
    expect((await read()).cadrePending, isTrue);
  });

  test('évaluation absente : rien n’est écrit ni enfilé', () async {
    final result = await repo.setAnnoncee('ev-1', annoncee: true);
    expect(result.isLeft(), isTrue);
    expect(
      await outbox.byId(EvaluationGesture.annonce.outboxId('ev-1')),
      isNull,
    );
  });

  test('un serveur d’avant Cours v2 : tout est annoncé', () async {
    await EvaluationViewApplier.on(db).apply([view()], clock);
    final row = await read();
    expect(row.brouillon, isFalse);
    expect(row.variante, isFalse);
  });
}
