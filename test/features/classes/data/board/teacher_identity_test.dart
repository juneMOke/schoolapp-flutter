import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/teacher_identity.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../classes_v2_fixtures.dart';

class _Server implements HttpClientAdapter {
  final asked = <RequestOptions>[];
  int status = 200;
  Object? body;
  void Function()? before;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options);
    before?.call();
    if (status == 0) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'coupé',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Database db;
  late _Server server;
  late CurrentUserContext user;
  late TeacherIdentity identity;

  setUp(() async {
    db = await openSchoolDb();
    await seedLevel(db);
    server = _Server();
    user = CurrentUserContext()..set('moi', schoolId: 'e');
    identity = TeacherIdentity(
      dio: Dio()..httpClientAdapter = server,
      meta: SyncMetaDao(db),
      currentUser: user,
      requiredAuth: const {'requiresAuth': true},
      now: () => 1,
    );
  });
  tearDown(() => db.close());

  Future<Set<String>> mine([String uid = 'moi']) =>
      ClassesBoardDao(db).classroomsOf(uid);

  Future<void> homeroom(String classroomId, String? teacherId) => db.update(
    'ref_classrooms',
    {'teacher_id': teacherId},
    where: 'id = ?',
    whereArgs: [classroomId],
  );

  Future<void> cours(String id, String classroomId, String owner) =>
      db.insert('ref_cours', {
        'id': id,
        'owner_uid': owner,
        'classroom_id': classroomId,
        'ligne_bareme_id': 'l',
        'synced_at': 1,
      });

  test('un titulaire sans cours voit sa classe, et elle seule', () async {
    await homeroom('$kLevel-A', 'prof');
    await homeroom('$kLevel-B', 'autre');
    expect(await mine(), isEmpty);

    server.body = {'teacherId': 'prof'};
    expect(await identity.refresh(), isTrue);
    expect(server.asked.single.path, '/api/v1/teachers/me');
    expect(server.asked.single.extra['requiresAuth'], isTrue);
    expect(await mine(), {'$kLevel-A'});
    // Rien de neuf : pas de relecture des écrans.
    expect(await identity.refresh(), isFalse);

    // Ses cours s'ajoutent ; un cours dans sa classe ne la double pas.
    await cours('c1', '$kLevel-A', 'moi');
    await cours('c2', '$kLevel-B', 'moi');
    expect(await mine(), {'$kLevel-A', '$kLevel-B'});
  });

  test('un titulaire remplacé ne voit plus la classe', () async {
    await homeroom('$kLevel-A', 'prof');
    server.body = {'teacherId': 'prof'};
    await identity.refresh();
    await homeroom('$kLevel-A', 'autre');
    expect(await mine(), isEmpty);
  });

  test('coupure, refus ou serveur ancien gardent la dernière fiche', () async {
    await homeroom('$kLevel-A', 'prof');
    server.body = {'teacherId': 'prof'};
    await identity.refresh();
    for (final status in [0, 400, 403, 404, 500]) {
      server
        ..status = status
        ..body = {'message': 'non'};
      expect(await identity.refresh(), isFalse, reason: '$status');
      expect(await mine(), {'$kLevel-A'}, reason: '$status');
    }
  });

  test('« aucune fiche » efface, sans jamais prendre une classe sans '
      'titulaire', () async {
    await homeroom('$kLevel-A', 'prof');
    await homeroom('$kLevel-B', null);
    server.body = {'teacherId': 'prof'};
    await identity.refresh();
    server.body = {'teacherId': null};
    expect(await identity.refresh(), isTrue);
    expect(await mine(), isEmpty);
  });

  test('la fiche d’un compte ne sert pas à un autre', () async {
    await homeroom('$kLevel-A', 'prof');
    server.body = {'teacherId': 'prof'};
    await identity.refresh();
    expect(await mine('collègue'), isEmpty);
    // Compte inconnu : rien, même devant des cours sans propriétaire.
    await cours('c3', '$kLevel-A', '');
    expect(await mine(''), isEmpty);
  });

  test('une réponse arrivée après un changement d’école est jetée', () async {
    await homeroom('$kLevel-A', 'prof');
    server
      ..body = {'teacherId': 'prof'}
      ..before = () => user.set('moi', schoolId: 'autre-école');
    expect(await identity.refresh(), isFalse);
    expect(await mine(), isEmpty);
  });
}
