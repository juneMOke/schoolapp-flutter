import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_pull_handlers.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../core/offline/offline_full_test_db.dart';

/// Les deux flux du serveur : les brouillons tus à qui n'a pas
/// `schedule.write`, le curseur avancé quand même (A17).
class _Feeds implements HttpClientAdapter {
  bool writer = false;
  int revision = 3;
  String? draft = 'd1';

  /// La dernière écriture, en rang de curseur.
  int clock = 10;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    final from = int.parse(options.queryParameters['cursor'] ?? '0');
    final cells = options.path.contains('cells');
    final items = <Map<String, dynamic>>[
      if (from < clock)
        if (cells) ...[
          _cell('PUBLISHED', null, 'MON'),
          if (writer && draft != null) _cell('DRAFT', draft, 'TUE'),
        ] else
          {
            'id': 'h',
            'classroomId': 'c7a',
            'academicYearId': 'y',
            'publishedVersion': 1,
            'draftId': writer ? draft : null,
            'revision': revision,
          },
    ];
    return items.isEmpty
        ? ResponseBody.fromString('', 304)
        : ResponseBody.fromString(
            jsonEncode({
              'items': items,
              'hasMore': false,
              'nextWatermark': '$clock',
              'serverTime': '2026-12-28T10:00:00Z',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
  }

  static Map<String, dynamic> _cell(String status, String? draft, String day) =>
      {
        'classroomId': 'c7a',
        'classroomLabel': '7e A',
        'status': status,
        'draftId': draft,
        'day': day,
        'slotId': 's1',
        'startMinute': 450,
        'endMinute': 500,
        'coursId': 'math',
        'teacherId': 't1',
      };

  @override
  void close({bool force = false}) {}
}

void main() {
  late Database db;
  late _Feeds feeds;

  setUp(() async {
    db = await openFullOfflineDb();
    feeds = _Feeds();
  });
  tearDown(() => db.close());

  ClassTimetableReader reader({required bool writer}) => ClassTimetableReader(
    db,
    SyncMetaDao(db),
    schoolId: () => 'school',
    seesDrafts: () => writer,
  );

  Future<void> pullAs({required bool writer}) async {
    feeds.writer = writer;
    final dao = TimetableDao(db);
    final dio = Dio()..httpClientAdapter = feeds;
    final runner = KeysetPullRunner(SyncMetaDao(db));
    final user = CurrentUserContext()..set('u', schoolId: 'school');
    for (final handler in [
      TimetableFeedPullHandler.headers(
        dao,
        dio,
        runner,
        user,
        const {},
        seesDrafts: () => writer,
      ),
      TimetableFeedPullHandler.cells(
        dao,
        dio,
        runner,
        user,
        const {},
        seesDrafts: () => writer,
      ),
    ]) {
      expect((await handler.run()).isRight(), isTrue);
    }
  }

  Future<ClassTimetableView> open({required bool writer}) =>
      reader(writer: writer).load(
        const TimetableClassOption(
          classroomId: 'c7a',
          name: '7e A',
          cycleCode: 'SEC',
          cycleName: 'Sec',
          levelCode: 'L7',
          levelName: '7e',
        ),
      );

  test('tablette partagée : l’enseignant tire d’abord, la direction reçoit '
      'quand même les brouillons', () async {
    await pullAs(writer: false);
    expect((await open(writer: false)).hasDraft, isFalse);
    expect(
      await db.query(TimetableDao.cells, where: "status = 'DRAFT'"),
      isEmpty,
      reason: 'aucun brouillon dans la base de l’enseignant (DR2)',
    );
    // La direction n'a pas encore tiré : les brouillons d'ailleurs manquent.
    expect((await open(writer: true)).othersKnown, isFalse);

    await pullAs(writer: true);
    final view = await open(writer: true);
    expect(view.header!.draftId, 'd1');
    expect(view.draft, hasLength(1));
    expect(view.othersKnown, isTrue);
  });

  test('la direction a tiré, puis l’enseignant : le brouillon et sa révision '
      'restent, le publié avance', () async {
    await pullAs(writer: true);
    feeds
      ..clock = 11
      ..revision = 4;
    await pullAs(writer: false);
    var view = await open(writer: true);
    expect(view.header!.draftId, 'd1');
    // La révision que la direction a VUE : publier avec celle d'un geste
    // qu'elle n'a pas reçu passerait la garde du serveur.
    expect(view.header!.revision, 3);
    expect(view.draft, hasLength(1));

    feeds
      ..clock = 12
      ..revision = 5
      ..draft = null;
    await pullAs(writer: false);
    await pullAs(writer: true);
    view = await open(writer: true);
    expect(view.hasDraft, isFalse, reason: 'clos ailleurs, le sien le dit');
    expect(view.header!.revision, 5);
  });

  test('une école sans aucune case est connue dès le premier tirage', () async {
    expect(await reader(writer: true).everPulled(), isFalse);
    feeds.clock = 0;
    await pullAs(writer: true);
    expect(await reader(writer: true).everPulled(), isTrue);
    expect((await open(writer: true)).othersKnown, isTrue);
  });
}
