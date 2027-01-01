import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/online/calendar_online_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/repositories/school_calendar_repository_impl.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_draft_visibility.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_events_outbox_handler.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';
import 'package:school_app_flutter/features/school_calendar/data/wire/calendar_wire.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/offline_full_test_db.dart';

const _teacher = ['calendar.read'];
const _direction = ['calendar.read', 'calendar.publish'];

/// Un serveur qui, comme le vrai, cache les brouillons à qui n'écrit pas et
/// avance le curseur jusqu'au bout pour tous.
class _Server implements HttpClientAdapter {
  List<String> rights = _teacher;
  final cursors = <String?>[];
  int revision = 1;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method == 'POST') {
      final events = (options.data as Map)['events'] as List;
      return _json({
        'results': [
          for (final e in events)
            {
              'id': (e as Map)['id'],
              'outcome': 'APPLIED',
              'revision': ++revision,
            },
        ],
      });
    }
    final cursor = options.queryParameters['cursor'] as String?;
    cursors.add(cursor);
    return _json({
      'items': [
        if (cursor == null && canSeeCalendarDrafts(rights))
          {
            'id': 'cal',
            'yearLabel': '2027-2028',
            'status': 'DRAFT',
            'startDate': '2027-09-06',
            'endDate': '2028-07-07',
            'framework': 'AWAITED',
            'revision': 1,
            'serverUpdatedAt': '2026-12-01T08:00:00Z',
          },
      ],
      'nextWatermark': 'fin',
      'hasMore': false,
      'serverTime': '2026-12-27T08:30:00Z',
    });
  }

  ResponseBody _json(Object body) => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

SchoolEventRecord _record(String id, {String title = 'Fête'}) =>
    SchoolEventRecord(
      element: CalendarElement(
        id: id,
        source: CalendarSource.school,
        nature: CalendarNature.schoolLife,
        title: title,
        startDate: DateTime.utc(2027, 10, 1),
        endDate: DateTime.utc(2027, 10, 1),
        scope: const SchoolScope(),
      ),
      calendarId: 'cal',
      clientUpdatedAtMs: 10,
    );

/// Une tablette que plusieurs comptes se partagent, et les gestes qui
/// s'enchaînent : ce que la revue du 28/12 avait trouvé.
void main() {
  late Database db;
  late _Server server;
  late Dio dio;
  late CalendarEventDao events;
  final user = CurrentUserContext()..set('u', schoolId: 's');

  setUp(() async {
    db = await openFullOfflineDb();
    server = _Server();
    dio = Dio()..httpClientAdapter = server;
    events = CalendarEventDao(db);
  });
  tearDown(() => db.close());

  Future<void> pull(List<String> rights) async {
    server.rights = rights;
    final result = await CalendarPullHandler(
      feed: CalendarFeed.calendars(CalendarReferenceDao(db)),
      dio: dio,
      runner: KeysetPullRunner(SyncMetaDao(db)),
      currentUser: user,
      requiredAuth: const {},
      seesDrafts: () => canSeeCalendarDrafts(rights),
    ).run();
    expect(result.isRight(), isTrue);
  }

  Future<int> revision() async =>
      (await db.query('school_calendars')).single['revision']! as int;

  test(
    'un enseignant tire d’abord : la direction reçoit le brouillon',
    () async {
      await pull(_teacher);
      expect(await db.query('school_calendars'), isEmpty);

      await pull(_direction);
      expect(await db.query('school_calendars'), hasLength(1));

      // Chacun reprend ensuite à son propre curseur.
      await pull(_teacher);
      await pull(_direction);
      expect(server.cursors, [null, null, 'fin', 'fin']);
    },
  );

  test('relire la même version n’efface pas un refus', () async {
    PulledEvent pulled(int at) => PulledEvent(_record('e'), at);
    await events.applyPulled([pulled(100)], schoolId: 's', nowMs: 1);
    await CalendarEventDao.saveLocal(
      db,
      _record('e', title: 'Refusé'),
      schoolId: 's',
      nowMs: 200,
    );
    final sent = (await events.pending('s')).single.clientUpdatedAtMs;
    await events.markRejected(
      id: 'e',
      pushedAt: sent,
      code: 'CALENDAR_OUT_OF_YEAR',
    );

    await events.applyPulled([pulled(100)], schoolId: 's', nowMs: 2);
    var line = (await events.eventsOf('cal')).single;
    expect(line.element.title, 'Refusé');
    expect(line.errorCode, 'CALENDAR_OUT_OF_YEAR');

    // Une version plus récente, elle, l'emporte et lève la marque.
    await events.applyPulled([pulled(300)], schoolId: 's', nowMs: 3);
    line = (await events.eventsOf('cal')).single;
    expect(line.element.title, 'Fête');
    expect(line.errorCode, isNull);
  });

  group('la révision suit nos gestes', () {
    late SchoolCalendarRepositoryImpl repository;

    Future<void> push() async {
      final entry = (await OutboxDao(db).pendingReady(1 << 50)).single;
      await CalendarEventsOutboxHandler(
        dio: dio,
        dao: events,
        outbox: OutboxDao(db),
        requiredAuth: const {},
      ).dispatch(entry);
    }

    setUp(() async {
      await pull(_direction);
      repository = SchoolCalendarRepositoryImpl(
        db: db,
        online: CalendarOnlineApi(dio, const {}),
        currentUser: user,
        ids: const IdGenerator(Uuid()),
      );
      for (final id in ['a', 'b']) {
        await repository.saveEvent(
          calendarId: 'cal',
          element: _record(id).element,
        );
      }
    });

    test('deux gestes acceptés l’avancent de deux', () async {
      await push();
      expect(await revision(), 3);
    });

    test('un autre appareil est passé : elle ne saute pas son geste', () async {
      server.revision = 5;
      await push();
      expect(await revision(), 1);
    });
  });

  test('des événements jamais descendus rendent la liste incomplète', () async {
    final repository = SchoolCalendarRepositoryImpl(
      db: db,
      online: CalendarOnlineApi(dio, const {}),
      currentUser: user,
      ids: const IdGenerator(Uuid()),
    );
    expect((await repository.library()).partial, isTrue);
    final meta = SyncMetaDao(db);
    for (final key in ['calendar_framework@s', 'calendar_events@s#drafts']) {
      await meta.setCursor(key, cursor: 'c', syncedAt: 1);
    }
    expect((await repository.library()).partial, isFalse);
  });
}
