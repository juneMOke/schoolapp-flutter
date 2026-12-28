import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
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
      engine: engine,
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
    ]);
    final teachers = (await repository.teachers()).getOrElse(() => []);
    expect(teachers.map((t) => t.id), ['t1', 't2']);
  });
}
