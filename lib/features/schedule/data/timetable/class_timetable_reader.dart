import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/schedule/data/sync/time_grids_pull_handler.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/pending_draft_gesture.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_draft_dao.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_pull_handlers.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_grid.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// La lecture locale de l'emploi du temps d'une classe : ses options de
/// choix, sa grille (par le code de son cycle, sinon la grille par défaut),
/// sa version publiée, son brouillon et son programme.
class ClassTimetableReader {
  final Database _db;
  final TimetableDao _dao;
  final TimeGridDao _grids;
  final SyncMetaDao _meta;
  final String? Function() _schoolId;
  final bool Function() _seesDrafts;

  /// [seesDrafts] : le compte construit les emplois du temps, le contrôle des
  /// conflits lui demande donc aussi les brouillons des autres classes.
  ClassTimetableReader(
    this._db,
    this._meta, {
    required String? Function() schoolId,
    bool Function()? seesDrafts,
  }) : _dao = TimetableDao(_db),
       _grids = TimeGridDao(_db),
       _schoolId = schoolId,
       _seesDrafts = seesDrafts ?? (() => false);

  /// Les cases sont-elles déjà descendues, avec ou sans les brouillons ? Une
  /// école sans aucune case n'a pas de curseur : la date du tirage fait foi.
  Future<bool> _pulled(String schoolId, {required bool seesDrafts}) async =>
      await _meta.getSyncedAt(
        timetableCursorKey(
          kScheduleTimetableCellsResource,
          schoolId,
          seesDrafts: seesDrafts,
        ),
      ) !=
      null;

  /// L'emploi du temps est-il déjà descendu sur l'appareil, pour quiconque ?
  /// Sinon, une classe sans séance ne veut rien dire.
  Future<bool> everPulled() async {
    final schoolId = _schoolId() ?? '';
    return await _pulled(schoolId, seesDrafts: false) ||
        await _pulled(schoolId, seesDrafts: true);
  }

  /// Les classes de l'année en cours, avec leur cycle et leur niveau.
  Future<List<TimetableClassOption>> classOptions() async {
    final rows = await _db.rawQuery('''
      SELECT c.id, c.name, c.room, g.code AS cycle_code, g.name AS cycle_name,
             g.period_type, l.code AS level_code, l.name AS level_name,
             l.catalog_level_code, h.published_version,
             ${PendingDraftGesture.shownDraftSql} AS open_draft_id
      FROM ref_classrooms c
      JOIN ref_academic_years y ON y.id = c.academic_year_id AND y.is_current = 1
      JOIN ref_school_level_groups g ON g.id = c.school_level_group_id
      JOIN ref_school_levels l ON l.id = c.school_level_id
      LEFT JOIN tt_class_timetables h ON h.classroom_id = c.id
      ORDER BY g.display_order, l.display_order, c.name
    ''');
    return [
      for (final r in rows)
        TimetableClassOption(
          classroomId: r['id']! as String,
          name: r['name']! as String,
          room: r['room'] as String?,
          cycleCode: r['cycle_code']! as String,
          cycleName: r['cycle_name']! as String,
          levelCode: r['level_code']! as String,
          levelName: r['level_name']! as String,
          periodType: r['period_type'] as String?,
          catalogLevelCode: r['catalog_level_code'] as String?,
          isPublished: r['published_version'] != null,
          hasDraft: r['open_draft_id'] != null,
        ),
    ];
  }

  /// Les cycles de l'année en cours, dans leur ordre, classes ou non.
  Future<List<TimetableCycle>> cycles() async {
    final rows = await _db.rawQuery('''
      SELECT g.code, g.name FROM ref_school_level_groups g
      JOIN ref_academic_years y ON y.id = g.academic_year_id AND y.is_current = 1
      ORDER BY g.display_order, g.name
    ''');
    return [
      for (final r in rows)
        TimetableCycle(code: r['code']! as String, name: r['name']! as String),
    ];
  }

  Future<ClassTimetableView> load(TimetableClassOption classroom) async {
    final grids = await _grids.all();
    final grid = TimeGrid.forCycle(classroom.cycleCode, grids.values);
    // Sans grille pour ce cycle alors que l'école en a : seuls les créneaux
    // hors grille (aucun le plus souvent, d'où l'écran « pas de grille ») —
    // jamais le mélange des créneaux de toutes les grilles.
    final slotRows = await _db.query(
      'ref_time_slots',
      where: grid != null
          ? 'time_grid_id = ? OR time_grid_id IS NULL'
          : grids.isEmpty
          ? null
          : 'time_grid_id IS NULL',
      whereArgs: grid == null ? null : [grid.id],
    );
    final slots = [
      for (final r in slotRows)
        TimeSlot(
          id: r['id']! as String,
          order: r['slot_order']! as int,
          startTime: r['start_time']! as String,
          endTime: r['end_time']! as String,
          label: r['label'] as String?,
        ),
    ]..sort(TimeSlot.compareByTime);
    final header = await _dao.headerOf(classroom.classroomId);
    final draftId = header?.draftId;
    final schoolId = _schoolId() ?? '';
    return ClassTimetableView(
      classroom: classroom,
      grid: grid,
      slots: slots,
      header: header,
      published: await _dao.cellsOf(
        classroom.classroomId,
        status: TimetableCellStatus.published,
      ),
      draft: draftId == null
          ? const []
          : await _dao.cellsOf(
              classroom.classroomId,
              status: TimetableCellStatus.draft,
              draftId: draftId,
            ),
      programme: await _dao.programmeOf(classroom.classroomId),
      othersKnown: await _pulled(schoolId, seesDrafts: _seesDrafts()),
      bookings: await _dao.bookingsOutside(classroom.classroomId),
      hasPending: await TimetableDraftDao(
        _db,
      ).hasPending(classroom.classroomId),
      ended: await TimetableDraftDao(_db).endedCells(classroom.classroomId),
      superseded: await TimetableDraftDao(
        _db,
      ).takeSuperseded(classroom.classroomId),
    );
  }

  /// Les sources de copie de [view] (R8) : les autres classes de la **même
  /// grille** qui ont un emploi du temps — le brouillon s'il y en a un, sinon
  /// la version publiée. Aucune : une liste vide (« aucune source »).
  Future<List<CopySource>> copySources(ClassTimetableView view) async {
    final grids = await _grids.all();
    final gridId = view.grid?.id;
    final sources = <CopySource>[];
    for (final option in await classOptions()) {
      if (option.classroomId == view.classroom.classroomId) continue;
      final grid = TimeGrid.forCycle(option.cycleCode, grids.values);
      if (grid?.id != gridId) continue;
      final header = await _dao.headerOf(option.classroomId);
      final draftId = header?.draftId;
      final cells = await _dao.cellsOf(
        option.classroomId,
        status: draftId == null
            ? TimetableCellStatus.published
            : TimetableCellStatus.draft,
        draftId: draftId,
      );
      if (cells.every((c) => c.isEmpty)) continue;
      sources.add(
        CopySource(
          classroom: option,
          isDraft: draftId != null,
          cells: cells,
          branchByCours: {
            for (final c in await _dao.programmeOf(option.classroomId))
              c.coursId: c.branchId,
          },
        ),
      );
    }
    return sources;
  }

  Future<void> discard(List<ClassTimetableCell> cells) =>
      TimetableDraftDao(_db).discard(cells);
}
