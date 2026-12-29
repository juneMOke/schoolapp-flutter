import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_draft_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_draft_outbox_handler.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/offline/offline_full_test_db.dart';
import 'support/draft_server.dart';

const _slot = TimeSlot(
  id: 's1',
  order: 1,
  startTime: '07:30:00',
  endTime: '08:20:00',
);
const _math = TimetableCourse(
  coursId: 'math',
  classroomId: 'c7a',
  branchId: 'b',
  branchLabel: 'Maths',
);
const _classroom = TimetableClassOption(
  classroomId: 'c7a',
  name: '7e A',
  cycleCode: 'SEC',
  cycleName: 'Sec',
  levelCode: 'L7',
  levelName: '7e',
);

/// Un brouillon abandonné alors que son « commencer » est en route, ou parti
/// sans réponse : il ne revient pas, et celui d'un autre n'est jamais détruit.
void main() {
  late Database db;
  late DraftServer server;
  late TimetableEditor editor;
  late DateTime now;

  setUp(() async {
    db = await openFullOfflineDb();
    server = DraftServer();
    now = DateTime.utc(2026, 10, 1, 8);
    editor = TimetableEditor(
      db: db,
      dio: Dio(),
      requiredAuth: const {},
      ids: const IdGenerator(Uuid()),
      schoolId: () => 'school',
      now: () => now,
    );
  });
  tearDown(() => db.close());

  Future<ClassTimetableView> view() async {
    final dao = TimetableDao(db);
    final header = await dao.headerOf('c7a');
    return ClassTimetableView(
      classroom: _classroom,
      grid: null,
      slots: const [_slot],
      header: header,
      published: const [],
      draft: header?.draftId == null
          ? const []
          : await dao.cellsOf(
              'c7a',
              status: TimetableCellStatus.draft,
              draftId: header!.draftId,
            ),
      programme: const [_math],
      othersKnown: true,
    );
  }

  Future<String> start() async {
    now = now.add(const Duration(seconds: 1));
    await editor.start(await view());
    return (await view()).header!.draftId!;
  }

  Future<void> place(Weekday day) async {
    now = now.add(const Duration(seconds: 1));
    await editor.setCells(await view(), [CellChange(day, _slot, _math)]);
  }

  Future<void> abandon() async {
    now = now.add(const Duration(seconds: 1));
    expect((await editor.abandon(await view())).isRight(), isTrue);
  }

  Future<OutboxDispatchResult> flush() async {
    now = now.add(const Duration(seconds: 1));
    final entry = (await OutboxDao(
      db,
    ).pendingReady(now.millisecondsSinceEpoch)).first;
    return TimetableDraftOutboxHandler(
      dio: Dio()..httpClientAdapter = server,
      dao: TimetableDraftDao(db),
      outbox: OutboxDao(db),
      requiredAuth: const {},
      now: () => now.millisecondsSinceEpoch,
    ).dispatch(entry);
  }

  Future<List<String>> pending() async => [
    for (final g in await TimetableDraftDao(db).pending()) g.key,
  ];

  test('abandonné avant l’accusé : le serveur l’abandonne aussi', () async {
    final draft = await start();
    await place(Weekday.tue);
    server.meanwhile = abandon;
    await flush();
    expect((await view()).hasDraft, isFalse);
    expect(await pending(), ['ABANDON:$draft']);

    await flush();
    expect(server.open, isNull);
    expect(server.drafts[draft], 'ABANDONED');
    expect(await pending(), isEmpty);
    expect((await view()).hasDraft, isFalse);
    expect(
      [for (final b in server.batches) b.first],
      ['START:$draft', 'ABANDON:$draft'],
    );
  });

  test('abandonné après une réponse perdue : le commencer est éclairci, puis '
      'abandonné une seule fois', () async {
    final draft = await start();
    server.loseResponse = true;
    expect((await flush()).outcome, OutboxDispatchOutcome.retry);
    expect(server.open, draft);

    await abandon();
    expect((await view()).hasDraft, isFalse);
    await flush();
    await flush();
    expect(server.open, isNull);
    expect(server.drafts, {draft: 'ABANDONED'});
    expect(server.batches, [
      ['START:$draft'],
      ['START:$draft'],
      ['ABANDON:$draft'],
    ]);
    expect(await pending(), isEmpty);
  });

  for (final lost in [false, true]) {
    test('il avait rejoint le brouillon d’un autre poste '
        '(${lost ? 'réponse perdue' : 'avant l’accusé'}) : celui-ci reste '
        'ouvert', () async {
      server.openElsewhere('autre');
      await start();
      if (lost) {
        server.loseResponse = true;
        await flush();
        await abandon();
      } else {
        server.meanwhile = abandon;
      }
      await flush();
      expect(server.open, 'autre');
      expect(await pending(), isEmpty);
      expect((await view()).header!.draftId, 'autre');
      expect(
        server.batches.expand((b) => b).where((k) => k.startsWith('ABANDON')),
        isEmpty,
      );
    });
  }

  test('réponse perdue, abandon, puis un nouveau brouillon : l’ancien se '
      'ferme avant que le nouveau ne parte, avec ses cases', () async {
    final old = await start();
    await place(Weekday.mon);
    server.loseResponse = true;
    await flush();
    await abandon();
    final fresh = await start();
    await place(Weekday.wed);
    expect((await view()).header!.draftId, fresh);

    await flush();
    expect(server.batches.last, ['START:$old'], reason: 'savoir d’abord');
    await flush();
    expect(server.batches.last, [
      'ABANDON:$old',
      'START:$fresh',
      'CELL:$fresh:WED:s1',
    ]);
    expect(server.open, fresh);
    expect(server.cells['$fresh:WED'], 'math');
    expect(await pending(), isEmpty);
    final after = await view();
    expect(after.header!.draftId, fresh);
    expect(after.draft.single.syncState, RecordSyncState.synced);
  });

  test('un commencer refusé puis abandonné n’a plus rien à dire', () async {
    final draft = await start();
    server.loseResponse = true;
    await flush();
    server
      ..drafts[draft] = 'ABANDONED'
      ..open = null;
    await abandon();
    await flush();
    expect(await pending(), isEmpty);
    expect((await view()).header!.errorCode, isNull);
  });

  test(
    'l’accusé d’un abandon ne ferme pas le brouillon descendu depuis',
    () async {
      final old = await start();
      await flush();
      await abandon();
      server.meanwhile = () =>
          db.update(TimetableDao.headers, {'draft_id': 'suivant'});
      await flush();
      expect(server.drafts[old], 'ABANDONED');
      expect((await view()).header!.draftId, 'suivant');
    },
  );

  test('jamais parti : rien ne part', () async {
    await start();
    await abandon();
    expect(await pending(), isEmpty);
    expect((await flush()).outcome, OutboxDispatchOutcome.acked);
    expect(server.batches, isEmpty);
  });
}
