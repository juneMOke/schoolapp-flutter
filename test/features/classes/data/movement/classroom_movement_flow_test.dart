import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_local_data_source.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_api.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_enrollments.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_ids.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_outbox_handler.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_read_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_repository_impl.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sync_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_student_remap_dao.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../classes_v2_fixtures.dart';

const _a = '$kLevel-A', _b = '$kLevel-B';
const _author = (name: 'Agent', role: 'SECRETARY');

/// Un serveur de poche : applique tout, sauf ce que [skip] refuse.
class _Server implements ClassroomMovementApi {
  final List<Map<String, Object?>> bodies = [];
  final Map<String, String> skip = {};

  /// Où chaque élève est, pour le serveur.
  final Map<String, String> membership = {};
  final Map<String, List<Map<String, Object?>>> _applied = {};
  DioException? failure;

  @override
  Future<MovementAck> push(
    Map<String, dynamic> extras,
    Map<String, Object?> body,
  ) async {
    bodies.add(body);
    final error = failure;
    if (error != null) throw error;
    final m = body['movement']! as Map;
    final moves = m['kind'] == 'UNDO'
        ? [
            for (final l in _applied[m['revertsId']]!)
              {
                'studentId': l['studentId'],
                'fromClassroomId': l['toClassroomId'],
                'toClassroomId': l['fromClassroomId'],
              },
          ]
        : m['moves'] as List;
    final applied = <Map<String, Object?>>[],
        skipped = <Map<String, Object?>>[];
    for (final raw in moves) {
      final move = (raw as Map).cast<String, Object?>();
      final id = move['studentId']! as String;
      final reason = skip[id];
      if (reason == null) {
        final to = move['toClassroomId'] as String?;
        final from = membership[id];
        to == null ? membership.remove(id) : membership[id] = to;
        applied.add({
          'studentId': id,
          'fromClassroomId': from,
          'toClassroomId': to,
          'transferId': from == null || to == null
              ? null
              : ClassroomMovementIds.transferOf(m['id'] as String, id),
          'membership': to == null ? null : memberJson(id, to),
        });
      } else {
        skipped.add({
          'studentId': id,
          'reason': reason,
          'membership': membership[id] == null
              ? null
              : memberJson(id, membership[id]!),
        });
      }
    }
    _applied[m['id'] as String] = applied;
    return MovementAck.parse({
      'movement': {'id': m['id'], 'serverUpdatedAt': '2026-12-28T10:00:00Z'},
      'applied': applied,
      'skipped': skipped,
      'classrooms': [
        {'id': _a, 'totalCount': 7, 'femaleCount': 3, 'maleCount': 4},
      ],
    });
  }

  @override
  Future<MovementPageDto> pull(
    Map<String, dynamic> extras, {
    required String academicYearId,
    required int limit,
    String? cursor,
  }) => throw UnimplementedError();
}

DioException _refusal(int status, String code) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: {'code': 'BUSINESS', 'detailCode': code},
  ),
);

void main() {
  late Database db;
  late _Server server;
  late ClassroomMovementRepositoryImpl repo;
  late ClassroomMovementOutboxHandler handler;
  late ClassroomMovementChangeBus bus;
  late List<MovementVerdict> verdicts;
  late ClassroomLocalDataSource local;
  late CurrentUserContext user;
  var now = 1000000;

  setUp(() async {
    db = await openSchoolDb();
    now = DateTime.utc(2026, 12, 28, 9).millisecondsSinceEpoch;
    server = _Server();
    bus = ClassroomMovementChangeBus();
    verdicts = [];
    bus.verdicts.listen(verdicts.add);
    local = ClassroomLocalDataSource(db);
    user = CurrentUserContext()..set('u1', schoolId: kSchool);
    final read = ClassroomMovementReadDao(db);
    repo = ClassroomMovementRepositoryImpl(
      read: read,
      write: ClassroomMovementWriteDao(db),
      bus: bus,
      currentUser: user,
      ids: const IdGenerator(Uuid()),
      now: () => now,
    );
    handler = ClassroomMovementOutboxHandler(
      api: server,
      read: read,
      sync: ClassroomMovementSyncDao(db),
      enrollments: ClassroomMovementEnrollments(db).call,
      ids: const IdGenerator(Uuid()),
      bus: bus,
      currentUser: user,
      extras: const {},
      now: () => now,
    );
    await seedLevel(db);
    for (final id in ['s1', 's2', 's3']) {
      await seedStudent(db, id);
    }
  });

  tearDown(() async {
    await bus.dispose();
    await db.close();
  });

  Future<String> record(MovementKind kind, List<MovementLine> lines) async {
    now += 1000;
    final result = await repo.record(
      academicYearId: kYear,
      schoolLevelId: kLevel,
      kind: kind,
      lines: lines,
      author: _author,
    );
    return result.getOrElse(() => fail('$result'));
  }

  Future<String> distribute() => record(MovementKind.distribution, const [
    MovementLine(studentId: 's1', to: _a),
    MovementLine(studentId: 's2', to: _b),
  ]);

  Future<String> move(String student, String from, String to) => record(
    MovementKind.transfer,
    [MovementLine(studentId: student, from: from, to: to)],
  );

  Future<MovementUndone> undo(String id) async {
    now += 1000;
    final result = await repo.undo(id, author: _author);
    return result.getOrElse(() => fail('$result'));
  }

  Future<void> enrollment(
    String studentId,
    SyncState state, {
    int? syncedAt,
    String? reviewNote,
  }) => db.update(
    'enrollments',
    {
      'sync_status': state.dbValue,
      'synced_at': syncedAt,
      'review_note': reviewNote,
    },
    where: 'student_id = ?',
    whereArgs: [studentId],
  );

  Future<List<ClassroomMovement>> history() async => (await repo.history(
    academicYearId: kYear,
    schoolLevelId: kLevel,
  )).getOrElse(() => fail('historique illisible'));

  /// Un tour de file, comme le moteur : du plus ancien au plus récent.
  Future<List<OutboxDispatchOutcome>> flush() async {
    final outcomes = <OutboxDispatchOutcome>[];
    for (final entry in await OutboxDao(db).pendingAll()) {
      final result = await handler.dispatch(entry);
      outcomes.add(result.outcome);
      if (result.outcome == OutboxDispatchOutcome.acked) {
        await OutboxDao(db).markAcked(entry.id);
      } else if (result.outcome == OutboxDispatchOutcome.failed) {
        await OutboxDao(db).markSyncError(entry.id, result.error);
      }
    }
    await pumpEventQueue();
    return outcomes;
  }

  /// Où l'écran met chaque élève : « A », « B », ou « — » sans classe.
  Future<Map<String, String>> places() async {
    final level = (await ClassesBoardDao(db).read(kYear)).level(kLevel)!;
    return {
      for (final c in level.classes)
        for (final s in c.students) s.id: c.letter,
      for (final s in level.unplaced) s.id: '—',
    };
  }

  Future<Set<String>> roster(String classroomId) async => {
    for (final m in await local.getRoster(classroomId)) m.studentId,
  };

  test(
    'répartir hors ligne : placés aussitôt, pour toute l’application',
    () async {
      await distribute();
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
      expect(await roster(_a), {'s1'});
      expect(
        await local.studentsWithPendingTransfer(
          studentIds: ['s1', 's3'],
          academicYearId: kYear,
        ),
        {'s1'},
        reason: 'l’appel attend que le serveur connaisse le placement',
      );
    },
  );

  test('l’accusé remplace la ligne provisoire, sans doublon', () async {
    final id = await distribute();
    expect(await flush(), [OutboxDispatchOutcome.acked]);
    expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
    final members = await db.query('ref_classroom_members');
    expect(members.map((m) => m['id']).toSet(), {'m-s1', 'm-s2'});
    expect(members.every((m) => m['movement_id'] == null), isTrue);
    expect(verdicts, isEmpty);
    final history = await repo.history(
      academicYearId: kYear,
      schoolLevelId: kLevel,
    );
    final movement = history.getOrElse(() => fail('')).single;
    expect(movement.id, id);
    expect(movement.syncState, RecordSyncState.synced);
    expect(movement.authorName, 'Agent');
    final counts = await db.query('ref_classrooms', where: "id = '$_a'");
    expect(counts.single['total_count'], 7);
  });

  test('le corps envoyé porte le lot et son auteur', () async {
    await distribute();
    await flush();
    final body = server.bodies.single;
    expect(body['authorId'], 'u1');
    final movement = body['movement']! as Map;
    expect(movement['kind'], 'DISTRIBUTION');
    expect(movement['moves'], [
      {'studentId': 's1', 'fromClassroomId': null, 'toClassroomId': _a},
      {'studentId': 's2', 'fromClassroomId': null, 'toClassroomId': _b},
    ]);
  });

  test('transférer : composé, puis scellé sous l’identifiant commun', () async {
    await distribute();
    await flush();
    final id = await move('s1', _a, _b);
    expect(await places(), {'s1': 'B', 's2': 'B', 's3': '—'});
    expect(await roster(_a), isEmpty);
    await flush();
    expect(await roster(_b), {'s1', 's2'});
    final transfer = (await db.query('classroom_transfers')).single;
    expect(transfer['id'], ClassroomMovementIds.transferOf(id, 's1'));
    expect(transfer['sync_status'], 'SYNCED');
  });

  test(
    'un transfert enchaîné sur un placement en attente suit l’ordre',
    () async {
      await distribute();
      await move('s1', _a, _b);
      expect((await places())['s1'], 'B');
      expect(await flush(), [
        OutboxDispatchOutcome.acked,
        OutboxDispatchOutcome.acked,
      ]);
      expect((await places())['s1'], 'B');
      expect(server.membership['s1'], _b);
    },
  );

  test('annuler avant l’envoi n’envoie rien', () async {
    final id = await distribute();
    final undone = await undo(id);
    expect(undone.restored, 2);
    expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
    expect(await flush(), isEmpty);
    expect(server.bodies, isEmpty);
    expect(await db.query('classroom_movements'), isEmpty);
  });

  group('annuler une répartition déjà partie', () {
    late String id;
    setUp(() async {
      id = await distribute();
      await flush();
    });

    test(
      'les élèves redeviennent sans classe, avant et après l’accusé',
      () async {
        await undo(id);
        expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
        expect(await flush(), [OutboxDispatchOutcome.acked]);
        expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
        expect((server.bodies.last['movement']! as Map)['moves'], isEmpty);
        expect(server.membership, isEmpty);
      },
    );

    test(
      'un tirage ne ramène pas l’élève tant que l’annulation attend',
      () async {
        await undo(id);
        await local.upsertMembers(
          members: [ClassroomMemberDto.fromJson(memberJson('s1', _a))],
          syncedAt: now,
        );
        expect((await places())['s1'], '—');
      },
    );

    test(
      'refusée : chacun retrouve sa classe et l’écran est prévenu',
      () async {
        await undo(id);
        server.failure = _refusal(422, 'UNDO_TOO_LATE');
        expect(await flush(), [OutboxDispatchOutcome.failed]);
        expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
        expect(verdicts.single.refusal, 'UNDO_TOO_LATE');
      },
    );

    test('un élève passé (MOVED_SINCE) garde sa classe', () async {
      await undo(id);
      server.skip['s2'] = 'MOVED_SINCE';
      await flush();
      expect(await places(), {'s1': '—', 's2': 'B', 's3': '—'});
      expect(verdicts.single.skipped, 1);
    });

    test('replacer aussitôt après : le nouveau placement gagne', () async {
      await undo(id);
      await record(MovementKind.placement, const [
        MovementLine(studentId: 's1', to: _b),
      ]);
      expect((await places())['s1'], 'B');
      await flush();
      expect((await places())['s1'], 'B');
      expect(await roster(_a), isEmpty);
    });

    test('seuls les élèves restés en place reviennent', () async {
      await move('s1', _a, _b);
      final undone = await undo(id);
      expect((undone.restored, undone.kept), (1, 1));
      expect(await places(), {'s1': 'B', 's2': '—', 's3': '—'});
    });

    test('plus de 24 h après, l’annulation est refusée sur place', () async {
      now += const Duration(hours: 25).inMilliseconds;
      final result = await repo.undo(id, author: _author);
      expect(
        result.fold((f) => f, (_) => null),
        const MovementRefusedFailure(MovementRefusal.tooLate),
      );
    });

    test('un mouvement ne s’annule qu’une fois', () async {
      await undo(id);
      final again = await repo.undo(id, author: _author);
      expect(
        again.fold((f) => f, (_) => null),
        const MovementRefusedFailure(MovementRefusal.notReversible),
      );
    });
  });

  test('annuler un geste parti sans réponse : les deux se suivent', () async {
    final id = await distribute();
    server.failure = _refusal(503, 'DOWN');
    expect(await flush(), [OutboxDispatchOutcome.retry]);
    await undo(id);
    expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
    server.failure = null;
    await flush();
    expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
    expect(server.membership, isEmpty);
    expect(await db.query('ref_classroom_members'), isEmpty);
  });

  test('l’original refusé, son annulation s’éteint sans partir', () async {
    final id = await distribute();
    server.failure = _refusal(503, 'DOWN');
    await flush();
    await undo(id);
    server.failure = _refusal(422, 'LEVEL_MISMATCH');
    expect(await flush(), [
      OutboxDispatchOutcome.failed,
      OutboxDispatchOutcome.acked,
    ]);
    expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
  });

  test('lot refusé : les élèves redeviennent à placer', () async {
    await distribute();
    server.failure = _refusal(422, 'UNKNOWN_CLASSROOM');
    expect(await flush(), [OutboxDispatchOutcome.failed]);
    expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
    expect(verdicts.single.refusal, 'UNKNOWN_CLASSROOM');
  });

  test('élève déjà placé ailleurs : la classe du serveur gagne', () async {
    await distribute();
    server
      ..skip['s1'] = 'ALREADY_PLACED'
      ..membership['s1'] = _b;
    await flush();
    expect(await places(), {'s1': 'B', 's2': 'B', 's3': '—'});
    expect(verdicts.single.skipped, 1);
  });

  test('le lot attend une inscription qui n’est pas encore partie', () async {
    await distribute();
    await enrollment('s1', SyncState.pendingSync);
    expect(await flush(), [OutboxDispatchOutcome.blocked]);
    expect(server.bodies, isEmpty);
    server.failure = _refusal(409, 'ENROLLMENT_NOT_YET_SYNCED');
    await enrollment('s1', SyncState.synced);
    expect(await flush(), [OutboxDispatchOutcome.blocked]);
  });

  test('une inscription refusée ne retient pas les autres élèves', () async {
    await distribute();
    await enrollment('s1', SyncState.syncError);
    expect(await flush(), [OutboxDispatchOutcome.acked]);
    expect(await places(), {'s1': '—', 's2': 'B', 's3': '—'});
    expect(verdicts.single.enrollmentRefused, 1);
  });

  test('l’heure d’un geste ne recule jamais derrière ce qu’on sait', () async {
    await distribute();
    await flush();
    now = DateTime.utc(2020).millisecondsSinceEpoch;
    await move('s1', _a, _b);
    final movement = (await db.query(
      'classroom_movements',
      where: "kind = 'TRANSFER'",
    )).single;
    final placedAt = DateTime.utc(2026, 9, 2, 8).millisecondsSinceEpoch;
    expect(movement['moved_at']! as int, greaterThan(placedAt));
  });

  test('l’historique tiré n’écrase pas un geste qui attend', () async {
    final id = await distribute();
    await ClassroomMovementSyncDao(db).applyPulled([
      for (final movementId in [id, const Uuid().v4()])
        MovementDeltaDto.tryParse({
          'id': movementId,
          'academicYearId': kYear,
          'schoolLevelId': kLevel,
          'kind': 'TRANSFER',
          'movedAt': '2026-12-01T08:00:00Z',
          'author': {'id': 'u2', 'name': 'Collègue'},
          'authorRole': 'DIRECTOR',
          'lines': [
            {
              'studentId': 's3',
              'fromClassroomId': _a,
              'toClassroomId': _b,
              'outcome': 'APPLIED',
            },
          ],
          'serverUpdatedAt': '2026-12-01T08:00:01Z',
        })!,
    ], now);
    final history = (await repo.history(
      academicYearId: kYear,
      schoolLevelId: kLevel,
    )).getOrElse(() => fail(''));
    expect(history, hasLength(2));
    expect(history.first.kind, MovementKind.distribution);
    expect(history.first.syncState, RecordSyncState.pending);
    expect(history.last.authorName, 'Collègue');
  });

  // Revue adversariale du 28 décembre 2026.
  group('revue', () {
    test('un doublon à rattacher garde son placement (F2, RE35)', () async {
      await distribute();
      await enrollment('s1', SyncState.syncError, reviewNote: '[]');
      await flush();
      // s2 est parti sans attendre ; s1 garde sa place, dans un geste à lui.
      expect(server.bodies, hasLength(1));
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
      expect(await flush(), [OutboxDispatchOutcome.blocked]);

      await EnrollmentStudentRemapDao(
        db,
      ).remap(enrollmentId: 'e-s1', toStudentId: 's9', nowMs: now);
      expect(await flush(), [OutboxDispatchOutcome.blocked]);
      await enrollment('s9', SyncState.synced);
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      final moves = (server.bodies.last['movement']! as Map)['moves'] as List;
      expect((moves.single as Map)['studentId'], 's9');
      expect(await places(), {'s9': 'A', 's2': 'B', 's3': '—'});
      expect(await db.query('ref_classroom_members'), hasLength(2));
      expect(await OutboxDao(db).pendingAll(), isEmpty);
    });

    test('un dossier déjà accepté puis refusé reste connu', () async {
      await distribute();
      await enrollment('s1', SyncState.syncError, syncedAt: 5);
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
      expect(verdicts, isEmpty);
    });

    test('un lot déjà parti ne se rejuge pas', () async {
      await distribute();
      server.failure = _refusal(503, 'PANNE');
      expect(await flush(), [OutboxDispatchOutcome.retry]);
      await enrollment('s1', SyncState.syncError);
      server.failure = null;
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      expect(server.bodies.last, server.bodies.first);
    });

    test('horloge reculée : l’annulation attend toujours l’original', () async {
      final id = await distribute();
      server.failure = _refusal(503, 'PANNE');
      await flush();
      now -= const Duration(hours: 1).inMilliseconds;
      await undo(id);
      server
        ..failure = null
        ..bodies.clear();
      while ((await OutboxDao(db).pendingAll()).isNotEmpty) {
        final outcomes = await flush();
        expect(outcomes, contains(OutboxDispatchOutcome.acked));
      }
      expect(
        [for (final b in server.bodies) (b['movement']! as Map)['kind']],
        ['DISTRIBUTION', 'UNDO'],
      );
      expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
    });

    test('le geste en attente d’un autre compte ne retient personne', () async {
      await distribute();
      await flush();
      await move('s1', _a, _b);
      user.set('u2', schoolId: kSchool);
      now += 1000;
      // Un autre élève, puis le même.
      await record(MovementKind.placement, const [
        MovementLine(studentId: 's3', to: _a),
      ]);
      await move('s1', _b, _a);
      server.bodies.clear();
      final outcomes = await flush();
      expect(outcomes, [
        OutboxDispatchOutcome.blocked,
        OutboxDispatchOutcome.acked,
        OutboxDispatchOutcome.acked,
      ]);
      // Le transfert de u1 attend encore, sans masquer la réponse.
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': 'A'});
      expect(await roster(_a), {'s1', 's3'});
    });

    test('deux gestes sans élève commun ne s’attendent pas', () async {
      await record(MovementKind.placement, const [
        MovementLine(studentId: 's1', to: _a),
      ]);
      await enrollment('s1', SyncState.pendingSync);
      await record(MovementKind.placement, const [
        MovementLine(studentId: 's2', to: _b),
      ]);
      expect(await flush(), [
        OutboxDispatchOutcome.blocked,
        OutboxDispatchOutcome.acked,
      ]);
    });

    test('annulé sur un autre poste : l’élève ne ressuscite pas', () async {
      final id = await distribute();
      await flush();
      await undo(id);
      server.failure = _refusal(422, 'MOVEMENT_ALREADY_REVERTED');
      expect(await flush(), [OutboxDispatchOutcome.failed]);
      expect(await places(), {'s1': '—', 's2': '—', 's3': '—'});
      expect(await db.query('ref_classroom_members'), isEmpty);
    });

    test('la pierre tombale atteint la copie mise de côté', () async {
      final id = await distribute();
      await flush();
      await undo(id);
      await ClassroomMovementSyncDao(db).forgetRemovedMember('m-s1');
      server.failure = _refusal(422, 'AUTRE_REFUS');
      await flush();
      expect(await places(), {'s1': '—', 's2': 'B', 's3': '—'});
    });

    test('un vieux transfert v1 ne masque pas la réponse', () async {
      await distribute();
      await flush();
      await db.insert('classroom_transfers', {
        'id': 't-v1',
        'student_id': 's1',
        'from_classroom_id': _a,
        'to_classroom_id': _b,
        'school_level_id': kLevel,
        'academic_year_id': kYear,
        'transferred_at': now,
        'sync_status': 'PENDING_SYNC',
      });
      await OutboxDao(db).enqueue(
        OutboxEntry(
          id: 'o-v1',
          aggregateType: 'CLASSROOM_TRANSFER',
          aggregateId: 't-v1',
          operation: OutboxOperation.create,
          payload: '{}',
          createdAt: now,
        ),
      );
      final id = await move('s1', _b, _a);
      final entry = (await OutboxDao(db).pendingAll()).singleWhere(
        (e) => e.id == ClassroomMovementIds.outboxEntry(id),
      );
      // Encore en file, il passe devant.
      expect(
        (await handler.dispatch(entry)).outcome,
        OutboxDispatchOutcome.blocked,
      );
      await OutboxDao(db).markSyncError('o-v1', 'refusé');
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
    });

    test('un élève qui a déjà une classe n’est pas placé deux fois', () async {
      await distribute();
      now += 1000;
      final again = await repo.record(
        academicYearId: kYear,
        schoolLevelId: kLevel,
        kind: MovementKind.placement,
        lines: const [MovementLine(studentId: 's1', to: _b)],
        author: _author,
      );
      again.fold(
        (f) => expect(
          (f as MovementRefusedFailure).refusal,
          MovementRefusal.nothingToMove,
        ),
        (_) => fail('un placement vide ne s’enregistre pas'),
      );
      expect(await db.query('classroom_movements'), hasLength(1));
      expect(await places(), {'s1': 'A', 's2': 'B', 's3': '—'});
    });

    test('la lecture par élève passe par son index', () async {
      final plan = await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT 1 FROM ref_classroom_members '
        "WHERE student_id = 's1' AND academic_year_id = '$kYear'",
      );
      expect('$plan', contains('idx_ref_members_student'));
    });

    test('déjà placé là où on le demandait : rien à signaler', () async {
      await record(MovementKind.autoPlacement, const [
        MovementLine(studentId: 's1', to: _a),
      ]);
      server
        ..skip['s1'] = 'ALREADY_PLACED'
        ..membership['s1'] = _a;
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      expect(verdicts, isEmpty);
      expect((await history()).single.effective, hasLength(1));
    });

    test('inscription refusée : l’élève est nommé, sa ligne reste', () async {
      await distribute();
      await enrollment('s1', SyncState.syncError);
      expect(await flush(), [OutboxDispatchOutcome.acked]);
      expect(verdicts.single.enrollmentRefused, 1);
      expect(verdicts.single.skipped, 0);
      final moves = (server.bodies.single['movement']! as Map)['moves'] as List;
      expect(moves, hasLength(1));
      final line = (await history()).single.lines.singleWhere(
        (l) => l.studentId == 's1',
      );
      expect(line.outcome, MovementLine.enrollmentRefused);
      expect(await places(), {'s1': '—', 's2': 'B', 's3': '—'});
    });

    test('un refus renvoyé à la main reste une erreur, sans envoi', () async {
      await distribute();
      server.failure = _refusal(422, 'LEVEL_MISMATCH');
      expect(await flush(), [OutboxDispatchOutcome.failed]);
      server
        ..failure = null
        ..bodies.clear();
      await db.update('outbox', {'status': 'PENDING', 'next_attempt_at': 0});
      expect(await flush(), [OutboxDispatchOutcome.failed]);
      expect(server.bodies, isEmpty);
    });
  });
}
