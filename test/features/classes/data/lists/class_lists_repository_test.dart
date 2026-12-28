import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart' show Either;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_homeroom_dao.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_api.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_pending_dao.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_repository_impl.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../classes_v2_fixtures.dart';

class _MockEngine extends Mock implements SyncEngine {}

class _Server implements HttpClientAdapter {
  final List<RequestOptions> calls = [];
  ResponseBody Function() answer = () => _file(utf8.encode('%PDF-1.7 liste'));

  /// La demande part, la réponse ne revient pas.
  DioExceptionType? lost;

  /// Compose sans fin.
  bool silent = false;

  static ResponseBody _file(
    List<int> bytes, {
    String type = 'application/pdf',
  }) => ResponseBody.fromBytes(
    bytes,
    200,
    headers: {
      'content-type': [type],
      'content-disposition': ['attachment; filename="liste-1ere-a.pdf"'],
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    if (lost case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    if (silent) {
      await cancelFuture;
      throw DioException.requestCancelled(
        requestOptions: options,
        reason: 'abandon',
      );
    }
    return answer();
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Database db;
  late _MockEngine engine;
  late _Server server;
  late ClassListsRepositoryImpl repository;
  late Future<SyncFlushReport> Function() onFlush;

  const request = ClassListRequest(
    academicYearId: kYear,
    classroomIds: ['$kLevel-A'],
    options: ClassListOptions(columns: {ClassListColumn.matricule}),
  );

  setUp(() async {
    db = await openSchoolDb();
    engine = _MockEngine();
    server = _Server();
    onFlush = () async => const SyncFlushReport();
    when(() => engine.flush()).thenAnswer((_) => onFlush());
    when(() => engine.isFlushing).thenReturn(false);
    when(() => engine.addFlushCompleteListener(any())).thenReturn(() {});
    // Le 429 se traduit dans l'intercepteur de l'application.
    final dio = Dio()
      ..httpClientAdapter = server
      ..interceptors.add(
        InterceptorsWrapper(
          onError: (e, handler) => handler.reject(
            e.response?.statusCode == 429
                ? e.copyWith(
                    error: ApiErrorParser.tooManyRequestsFailure(e.response),
                  )
                : e,
          ),
        ),
      );
    repository = ClassListsRepositoryImpl(
      api: ClassListsApi(dio, const {'requiresAuth': true}),
      pending: ClassListsPendingDao(db),
      homeroom: ClassHomeroomDao(db),
      engine: engine,
      currentUser: CurrentUserContext()..set('moi'),
    );
  });
  tearDown(() => db.close());

  Future<void> movement(
    String id, {
    String? from,
    String? to = '$kLevel-A',
    String status = 'PENDING_SYNC',
  }) async {
    await db.insert('classroom_movements', {
      'id': id,
      'academic_year_id': kYear,
      'school_level_id': kLevel,
      'kind': 'TRANSFER',
      'moved_at': 1,
      'sync_status': status,
    });
    await db.insert('classroom_movement_lines', {
      'movement_id': id,
      'student_id': 's-$id',
      'from_classroom_id': from,
      'to_classroom_id': to,
    });
  }

  Future<void> settle(String id) => db.update(
    'classroom_movements',
    {'sync_status': 'SYNCED'},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> outbox(
    String type,
    String aggregateId, {
    String? id,
    String author = 'moi',
    String status = 'PENDING',
    int next = 9999999999999,
  }) => db.insert('outbox', {
    'id': id ?? '$type:$aggregateId',
    'aggregate_type': type,
    'aggregate_id': aggregateId,
    'operation': 'CREATE',
    'payload': jsonEncode({'authorId': author}),
    'status': status,
    'created_at': 1,
    'next_attempt_at': next,
  });

  Future<int> nextAttempt(String id) async =>
      (await db.query(
            'outbox',
            where: 'id = ?',
            whereArgs: [id],
          )).single['next_attempt_at']!
          as int;

  /// Un élève de [classroom], connu du serveur.
  Future<void> placed(
    String id,
    String classroom, {
    String status = 'COMPLETED',
  }) async {
    await seedStudent(db, id, status: status);
    await db.insert('ref_classroom_members', {
      'id': 'm-$id',
      'student_id': id,
      'classroom_id': classroom,
      'academic_year_id': kYear,
      'student_first_name': 'P',
      'student_last_name': 'N',
      'student_gender': 'FEMALE',
      'status': 'ACTIVE',
      'updated_at': 1,
    });
  }

  Future<void> suspended(String id, {bool back = false}) =>
      db.insert('enrollment_suspensions', {
        'id': 'susp-$id',
        'school_id': kSchool,
        'enrollment_id': 'e-$id',
        'student_id': id,
        'academic_year_id': kYear,
        'suspended_at': '2026-12-01T08:00:00Z',
        if (back) 'reactivated_at': '2026-12-20T08:00:00Z',
        'updated_at': 1,
      });

  Failure? refusal(Either<Failure, Object?> result) =>
      result.fold((f) => f, (_) => null);

  group('F5 élargie', () {
    for (final (name, back) in [
      ('désactivation', false),
      ('réactivation', true),
    ]) {
      test('une $name en attente retient sa classe, elle seule', () async {
        await placed('s1', '$kLevel-A');
        await suspended('s1', back: back);
        await outbox('ENROLLMENT_SUSPENSION', 'e-s1');
        expect(
          refusal(await repository.download(request)),
          const ClassListHeldFailure(1),
        );
        const other = ClassListRequest(
          academicYearId: kYear,
          classroomIds: ['$kLevel-B'],
          options: ClassListOptions(columns: {}),
        );
        expect((await repository.download(other)).isRight(), isTrue);
      });
    }

    test('une annulation d’inscription en attente retient aussi', () async {
      await placed('s1', '$kLevel-A', status: 'CANCELLED');
      await outbox('ENROLLMENT', 'e-s1');
      expect(
        refusal(await repository.download(request)),
        const ClassListHeldFailure(1),
      );
    });

    test('refusée, ou simple correction de dossier : rien à retenir', () async {
      await placed('s1', '$kLevel-A');
      await suspended('s1');
      await outbox('ENROLLMENT_SUSPENSION', 'e-s1', status: 'SYNC_ERROR');
      await placed('s2', '$kLevel-A');
      await outbox('ENROLLMENT', 'e-s2');
      expect((await repository.download(request)).isRight(), isTrue);
    });
  });

  group('envoi avant téléchargement', () {
    test('ce qui attendait son délai repart, dans ces classes seulement, '
        'avec ce dont il dépend', () async {
      await movement('m1');
      await seedStudent(db, 's-m1');
      await movement('m2', from: '$kLevel-B', to: '$kLevel-C');
      await outbox('CLASSROOM_MOVEMENT', 'l', id: 'CLASSROOM_MOVEMENT:m1');
      await outbox('CLASSROOM_MOVEMENT', 'l', id: 'CLASSROOM_MOVEMENT:m2');
      await outbox('ENROLLMENT', 'e-s-m1');
      onFlush = () async {
        expect(await nextAttempt('CLASSROOM_MOVEMENT:m1'), 0);
        expect(await nextAttempt('ENROLLMENT:e-s-m1'), 0);
        expect(await nextAttempt('CLASSROOM_MOVEMENT:m2'), greaterThan(0));
        await settle('m1');
        return const SyncFlushReport(acked: 1);
      };
      expect((await repository.download(request)).isRight(), isTrue);
    });

    test('le geste plus ancien d’un autre élève du même lot repart', () async {
      await movement('m1');
      await db.insert('classroom_movement_lines', {
        'movement_id': 'm1',
        'student_id': 's-vieux',
        'to_classroom_id': '$kLevel-C',
      });
      await movement('vieux', from: '$kLevel-B', to: '$kLevel-C');
      await outbox('CLASSROOM_MOVEMENT', 'l', id: 'CLASSROOM_MOVEMENT:vieux');
      onFlush = () async {
        expect(await nextAttempt('CLASSROOM_MOVEMENT:vieux'), 0);
        await settle('m1');
        return const SyncFlushReport(acked: 1);
      };
      expect((await repository.download(request)).isRight(), isTrue);
    });

    test('tant que la file avance, même sans accusé ; 5 passages', () async {
      await movement('m1');
      var turns = 0;
      onFlush = () async {
        if (++turns == 4) await settle('m1');
        return const SyncFlushReport(blocked: 50);
      };
      expect((await repository.download(request)).isRight(), isTrue);
      expect(turns, 4);
      await movement('m3');
      turns = 10;
      expect((await repository.download(request)).isLeft(), isTrue);
      expect(turns, 15);
    });

    test('un envoi qui vient d’échouer garde son délai', () async {
      await movement('m1');
      const id = 'CLASSROOM_MOVEMENT:m1';
      await outbox('CLASSROOM_MOVEMENT', 'l', id: id);
      final seen = <int>[];
      onFlush = () async {
        seen.add(await nextAttempt(id));
        await db.update(
          'outbox',
          {'attempts': 1, 'next_attempt_at': 777},
          where: 'id = ?',
          whereArgs: [id],
        );
        return SyncFlushReport(acked: seen.length < 3 ? 1 : 0);
      };
      expect((await repository.download(request)).isLeft(), isTrue);
      expect(seen, [0, 777, 777]);
    });

    test('session à reconnecter : dit comme tel, rien ne part', () async {
      await movement('m1');
      onFlush = () async => const SyncFlushReport.authBlocked();
      expect(
        refusal(await repository.download(request)),
        isA<InvalidCredentialsFailure>(),
      );
      expect(server.calls, isEmpty);
    });

    test('le changement d’un autre compte : ses classes, à part', () async {
      await movement('m1', from: '$kLevel-B');
      await outbox(
        'CLASSROOM_MOVEMENT',
        'l',
        id: 'CLASSROOM_MOVEMENT:m1',
        author: 'collègue',
      );
      expect(
        refusal(await repository.download(request)),
        const ClassListHeldFailure(0, foreignClassroomIds: ['$kLevel-A']),
      );
      expect(await nextAttempt('CLASSROOM_MOVEMENT:m1'), greaterThan(0));
    });
  });

  group('sans réponse', () {
    for (final type in [
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.connectionTimeout,
    ]) {
      test('$type n’est pas une absence de réseau', () async {
        server.lost = type;
        expect(
          refusal(await repository.download(request)),
          isA<UncertainOutcomeFailure>(),
        );
        expect(
          refusal(await repository.setHomeroomTeacher('c1', 't1')),
          isA<UncertainOutcomeFailure>(),
        );
      });
    }

    test('le réseau coupé reste une absence de réseau', () async {
      server.lost = DioExceptionType.connectionError;
      expect(
        refusal(await repository.download(request)),
        isA<NetworkFailure>(),
      );
    });

    test('abandonné pendant la composition', () async {
      server.silent = true;
      final cancel = ClassListCancel();
      final asked = repository.download(request, cancel: cancel);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(server.calls, hasLength(1));
      cancel.ask();
      expect(refusal(await asked), isA<ClassListCancelledFailure>());
    });

    test('abandonné pendant l’envoi : le document n’est pas demandé', () async {
      final cancel = ClassListCancel();
      onFlush = () async {
        cancel.ask();
        return const SyncFlushReport();
      };
      final result = await repository.download(request, cancel: cancel);
      expect(refusal(result), isA<ClassListCancelledFailure>());
      expect(server.calls, isEmpty);
    });
  });

  test('titulaire : la réponse du serveur se pose sur la tablette', () async {
    await seedLevel(db);
    await db.update('ref_classrooms', {'room': '12'});
    server.answer = () => ResponseBody.fromString(
      jsonEncode({
        'id': '$kLevel-A',
        'academicYearId': kYear,
        'name': 'x',
        'teacherId': 't9',
        'teacherLastName': 'ZOLA',
        'teacherFirstName': 'Anne',
        'teacherSex': 'FEMALE',
      }),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
    await repository.setHomeroomTeacher('$kLevel-A', 't9');
    final row = (await db.query(
      'ref_classrooms',
      where: 'id = ?',
      whereArgs: ['$kLevel-A'],
    )).single;
    expect(
      [row['teacher_id'], row['teacher_last_name'], row['teacher_sex']],
      ['t9', 'ZOLA', 'FEMALE'],
    );
    expect(row['room'], '12');
  });

  test('la file part avant le document, puis le fichier arrive', () async {
    await movement('m1');
    onFlush = () async {
      expect(server.calls, isEmpty);
      await settle('m1');
      return const SyncFlushReport(acked: 1);
    };
    final document = (await repository.download(
      request,
    )).getOrElse(() => fail('refusé'));
    expect(document.fileName, 'liste-1ere-a.pdf');
    final call = server.calls.single;
    expect(call.method, 'POST');
    expect(call.path, '/api/v1/classrooms/lists.pdf');
    expect(call.data, request.toJson());
    expect(call.extra['requiresAuth'], isTrue);
  });

  for (final (name, from, to) in [
    ('entrant', null, '$kLevel-A'),
    ('sortant', '$kLevel-A', '$kLevel-B'),
  ]) {
    test('un mouvement $name encore en attente retient', () async {
      await movement('m1', from: from, to: to);
      final result = await repository.download(request);
      expect(result.fold((f) => f, (_) => null), const ClassListHeldFailure(1));
      expect(server.calls, isEmpty);
    });
  }

  test('un mouvement refusé, ou d’une autre classe, ne retient rien', () async {
    await movement('m1', status: 'SYNC_ERROR');
    await movement('m2', from: '$kLevel-B', to: '$kLevel-C');
    expect((await repository.download(request)).isRight(), isTrue);
  });

  test('un transfert de la version précédente retient aussi', () async {
    await db.insert('classroom_transfers', {
      'id': 't1',
      'student_id': 's1',
      'from_classroom_id': '$kLevel-B',
      'to_classroom_id': '$kLevel-A',
      'school_level_id': kLevel,
      'academic_year_id': kYear,
      'transferred_at': 1,
    });
    expect((await repository.download(request)).isLeft(), isTrue);
  });

  test('un envoi déjà en route est attendu, pas pris pour un retard', () async {
    await movement('m1');
    var turn = 0;
    when(() => engine.isFlushing).thenReturn(true);
    when(() => engine.addFlushCompleteListener(any())).thenAnswer((call) {
      Future<void>.microtask(() async {
        await settle('m1');
        (call.positionalArguments.single as void Function())();
      });
      return () {};
    });
    onFlush = () async =>
        turn++ == 0 ? const SyncFlushReport.skipped() : const SyncFlushReport();
    expect((await repository.download(request)).isRight(), isTrue);
  });

  test('un corps qui n’est pas un fichier est refusé', () async {
    server.answer = () =>
        _Server._file(utf8.encode('<html>'), type: 'text/html');
    final result = await repository.download(request);
    expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
  });

  test('429 : dit comme tel, sans relance ; 90 s pour composer', () async {
    server.answer = () => ResponseBody.fromString(
      '{}',
      429,
      headers: {
        'content-type': ['application/json'],
        'retry-after': ['5'],
      },
    );
    final result = await repository.download(request);
    expect(
      result.fold((f) => f, (_) => null),
      isA<TooManyRequestsFailure>().having(
        (f) => f.retryAfter,
        'retryAfter',
        const Duration(seconds: 5),
      ),
    );
    final call = server.calls.single;
    expect(call.receiveTimeout, const Duration(seconds: 90));
  });

  test('Excel : sa propre route', () async {
    server.answer = () => _Server._file(
      [0x50, 0x4B, 3, 4],
      type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    final result = await repository.download(
      ClassListRequest(
        academicYearId: kYear,
        classroomIds: const ['a'],
        options: request.options.copyWith(format: ClassListFormat.xlsx),
      ),
    );
    expect(result.isRight(), isTrue);
    expect(server.calls.single.path, '/api/v1/classrooms/lists.xlsx');
  });

  test('titulaire : posé, puis retiré ; enseignants par nom', () async {
    ResponseBody json(Object body) => ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
    server.answer = () => json({});
    expect((await repository.setHomeroomTeacher('c1', 't1')).isRight(), isTrue);
    expect((await repository.setHomeroomTeacher('c1', null)).isRight(), isTrue);
    expect(server.calls.map((c) => c.method).toSet(), {'PUT'});
    expect(server.calls.first.path, '/api/v1/classrooms/c1/homeroom-teacher');
    expect(server.calls.map((c) => c.data), [
      {'teacherId': 't1'},
      {'teacherId': null},
    ]);

    server.answer = () => json([
      {'id': 't2', 'lastName': 'ZOLA', 'firstName': 'Anne'},
      {'id': 't1', 'lastName': 'Banza', 'middleName': 'K', 'firstName': 'Luc'},
      {'lastName': 'sans id'},
      {'id': 't3', 'lastName': 'PARTI', 'active': false},
      {'id': 't4', 'lastName': 'ZOLA', 'firstName': 'Paul', 'active': true},
    ]);
    final teachers = (await repository.teachers()).getOrElse(() => []);
    expect(teachers.map((t) => t.id), ['t1', 't2', 't4']);
  });
}
