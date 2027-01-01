import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/features/schedule/data/datasources/offline/schedule_ref_local_data_source.dart';
import 'package:school_app_flutter/features/schedule/data/sync/time_grids_pull_handler.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/services/teacher_week_rows.dart';
import 'package:school_app_flutter/features/schedule/domain/teacher/teacher_class.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que l'emploi du temps d'un professeur lit sur la tablette au-delà de ses
/// propres séances : ses classes, leur calendrier et, pour la direction,
/// l'emploi du temps d'un autre professeur, tiré des versions **publiées**.
class TeacherTimetableReader {
  final Database _db;
  final ClassCalendarReader _calendar;
  final String? Function() _uid;

  const TeacherTimetableReader(
    this._db, {
    required ClassCalendarReader calendar,
    required String? Function() uid,
  }) : _calendar = calendar,
       _uid = uid;

  /// Les classes de [classroomIds], et celles des cours du compte connecté si
  /// [mine] : l'ordre (cycle, niveau, nom) fixe la couleur de chacune.
  Future<List<TeacherClass>> classes(
    Set<String> classroomIds, {
    required bool mine,
  }) async {
    final ids = {
      ...classroomIds,
      if (mine)
        for (final r in await _db.query(
          'ref_cours',
          distinct: true,
          columns: ['classroom_id'],
          where: 'owner_uid = ?',
          whereArgs: [ownerKey(_uid())],
        ))
          r['classroom_id']! as String,
    };
    if (ids.isEmpty) return const [];
    final rows = await _db.rawQuery('''
      SELECT c.id, c.name, c.room, c.total_count, g.code AS cycle_code,
             g.name AS cycle_name, g.period_type, l.code AS level_code,
             l.name AS level_name, l.catalog_level_code
      FROM ref_classrooms c
      JOIN ref_academic_years y ON y.id = c.academic_year_id AND y.is_current = 1
      JOIN ref_school_level_groups g ON g.id = c.school_level_group_id
      JOIN ref_school_levels l ON l.id = c.school_level_id
      WHERE c.id IN (${List.filled(ids.length, '?').join(', ')})
      ORDER BY g.display_order, l.display_order, c.name
    ''', ids.toList());
    return [
      for (final r in rows)
        TeacherClass(
          option: TimetableClassOption(
            classroomId: r['id']! as String,
            name: r['name']! as String,
            room: r['room'] as String?,
            cycleCode: r['cycle_code']! as String,
            cycleName: r['cycle_name']! as String,
            levelCode: r['level_code']! as String,
            levelName: r['level_name']! as String,
            periodType: r['period_type'] as String?,
            catalogLevelCode: r['catalog_level_code'] as String?,
          ),
          students: (r['total_count'] as int?) ?? 0,
        ),
    ];
  }

  Future<Map<String, ClassCalendarWeek>> calendars(
    List<TeacherClass> classes,
    DateTime monday,
  ) async => {
    for (final c in classes)
      c.id: await _calendar.week(
        c.option,
        monday,
        monday.add(const Duration(days: 6)),
      ),
  };

  /// Le retour des cours : le plus proche parmi les classes du professeur.
  /// [lessonDays] : classe → ses jours de séance.
  Future<LessonsReturn?> resumption(
    List<TeacherClass> classes, {
    required DateTime today,
    required Map<String, Set<Weekday>> lessonDays,
  }) async {
    DateTime? week;
    DateTime? nextDay;
    DateTime? earliest(DateTime? a, DateTime? b) =>
        a == null || (b != null && b.isBefore(a)) ? b : a;
    for (final c in classes) {
      final back = await _calendar.resumption(
        c.option,
        today: today,
        lessonDays: lessonDays[c.id] ?? const {},
      );
      week = earliest(week, back?.week);
      nextDay = earliest(nextDay, back?.nextDay);
    }
    return week == null ? null : LessonsReturn(week: week, nextDay: nextDay);
  }

  static const _publishedCells = '''
    FROM tt_cells t
    JOIN ref_classrooms c ON c.id = t.classroom_id
    JOIN ref_academic_years y ON y.id = c.academic_year_id AND y.is_current = 1
    WHERE t.status = 'PUBLISHED' AND t.teacher_id IS NOT NULL
      AND t.cours_id IS NOT NULL
  ''';

  /// Les professeurs qui ont au moins une séance publiée cette année.
  Future<List<TimetableTeacher>> teachers() async {
    final rows = await _db.rawQuery(
      'SELECT DISTINCT t.teacher_id, t.teacher_label, t.subject_label '
      '$_publishedCells ORDER BY t.teacher_label, t.subject_label',
    );
    final names = <String, String>{};
    final subjects = <String, Set<String>>{};
    for (final r in rows) {
      final id = r['teacher_id']! as String;
      names.putIfAbsent(id, () => (r['teacher_label'] as String?) ?? '');
      final subject = (r['subject_label'] as String?)?.trim() ?? '';
      if (subject.isNotEmpty) (subjects[id] ??= {}).add(subject);
    }
    return [
      for (final MapEntry(:key, :value) in names.entries)
        if (value.trim().isNotEmpty)
          TimetableTeacher(id: key, name: value, subjects: [...?subjects[key]]),
    ];
  }

  /// La semaine type de [teacherId], tirée des versions publiées.
  Future<WeeklyTimetable> timetableOf(
    String teacherId, {
    required String academicYearId,
  }) async {
    final cells = await _db.rawQuery(
      'SELECT t.* , c.room $_publishedCells AND t.teacher_id = ? ORDER BY t.id',
      [teacherId],
    );
    final slots = TeacherWeekRows.compose(
      slots: [
        for (final s in await ScheduleRefLocalDataSource(_db).getTimeSlots())
          GridTimeSlot(
            TimeSlot(
              id: s.id,
              order: s.slotOrder,
              startTime: s.startTime,
              endTime: s.endTime,
              label: s.label,
            ),
            s.timeGridId,
          ),
      ],
      usedSlotIds: {for (final c in cells) c['slot_id']! as String},
      grids: await TimeGridDao(_db).all(),
    );
    final byKey = {
      for (final c in cells) '${c['slot_id']}|${c['day']}': _cellOf(c),
    };
    return WeeklyTimetable(
      academicYearId: academicYearId,
      teacherId: teacherId,
      days: Weekday.values,
      rows: [
        for (final slot in slots)
          TimetableRow(
            timeSlot: slot,
            cells: {
              for (final day in Weekday.values)
                day: byKey['${slot.id}|${day.wire}'],
            },
          ),
      ],
    );
  }

  static TimetableCell _cellOf(Map<String, Object?> r) => TimetableCell(
    sessionId: r['id']! as String,
    coursId: r['cours_id']! as String,
    classroomId: r['classroom_id']! as String,
    classroomLabel: r['classroom_label']! as String,
    teacherId: r['teacher_id']! as String,
    teacherLabel: (r['teacher_label'] as String?) ?? '',
    subjectLabel: (r['subject_label'] as String?) ?? '',
    room: r['room'] as String?,
  );
}
