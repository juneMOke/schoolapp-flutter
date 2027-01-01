import 'dart:convert';

import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que l'enseignant prépare pour un chapitre commun, lu sur la tablette.
/// Notes et ressources vivent sur les chapitres de classe : on réunit celles
/// de toutes ses classes.
class ChapterSheetReader {
  final Database _db;
  final String? Function() _uid;

  const ChapterSheetReader(this._db, {required String? Function() uid})
    : _uid = uid;

  Future<ChapterSheet> read(TeacherCourse course, String chapterId) async {
    final owner = ownerKey(_uid());
    final copies = course.classChapters[chapterId] ?? const {};
    final lessons = [
      for (final l in course.programme.chapter(chapterId)?.lessons ?? const [])
        l.id as String,
    ];
    final rooms = {for (final c in course.courses) c.coursId: c.classroomId};
    final preparation = (await _db.query(
      TeacherProgrammeTables.preparation,
      where: 'chapitre_id = ? AND owner_uid = ?',
      whereArgs: [chapterId, owner],
    )).firstOrNull;
    final reached = await _db.query(
      TeacherProgrammeTables.atteint,
      where: 'chapitre_id = ? AND cours_id IN (${_marks(rooms.length)})',
      whereArgs: [chapterId, ...rooms.keys],
    );
    final versions = await _db.query(
      TeacherProgrammeTables.version,
      where: 'owner_uid = ? AND lecon_id IN (${_marks(lessons.length)})',
      whereArgs: [owner, ...lessons],
    );
    final marks = await _db.query(
      TeacherProgrammeTables.suivi,
      columns: [
        'lecon_id',
        'cours_id',
        'decision',
        'decision_message',
        'sync_status',
      ],
      where:
          'lecon_id IN (${_marks(lessons.length)}) '
          'AND cours_id IN (${_marks(rooms.length)})',
      whereArgs: [...lessons, ...rooms.keys],
    );
    final dao = ChapitreDao(_db);
    final notes = [for (final id in copies.values) ...await dao.notesOf(id)]
      ..sort((a, b) => b.ecriteLe.compareTo(a.ecriteLe));
    return ChapterSheet(
      goals: [
        for (final g in _maps(preparation?['objectifs_json']))
          ChapterGoal(
            id: g['id'] as String,
            text: g['texte'] as String? ?? '',
            reachedIn: {
              for (final r in reached)
                if (r['objectif_id'] == g['id'] && r['atteint'] == 1)
                  ?rooms[r['cours_id']],
            },
          ),
      ],
      strategies: [
        ..._list(preparation?['strategies_json']).whereType<String>(),
      ],
      notes: notes,
      resources: [
        for (final id in copies.values) ...await dao.ressourcesOf(id),
      ],
      contents: {
        for (final v in versions)
          if ([for (final b in _list(v['blocs_json'])) ?LessonBlock.tryParse(b)]
              case final blocks when blocks.isNotEmpty)
            v['lecon_id']! as String: blocks,
      },
      evaluations: await _evaluations(copies, rooms),
      redo: [
        for (final m in marks)
          if (m['decision'] == 'REPRISE_DEMANDEE')
            (
              lessonId: m['lecon_id']! as String,
              classroomId: rooms[m['cours_id']]!,
              message: m['decision_message'] as String?,
            ),
      ],
      refused: [
        ?preparation,
        ...reached,
        ...versions,
        ...marks,
      ].any((r) => r['sync_status'] == SyncState.syncError.dbValue),
    );
  }

  /// Par date, puis dans l'ordre des classes.
  Future<List<ChapterEvaluation>> _evaluations(
    Map<String, String> copies,
    Map<String, String> rooms,
  ) async {
    final rows = await _db.query(
      'evaluation',
      columns: [
        'id',
        'cours_id',
        'type',
        'titre',
        'eval_date',
        'chapitre_ids_json',
      ],
      where: 'cours_id IN (${_marks(copies.length)})',
      whereArgs: [...copies.keys],
      orderBy: 'eval_date, rowid',
    );
    return [
      for (final r in rows)
        if (rooms[r['cours_id']] case final room?)
          if (_list(r['chapitre_ids_json']).contains(copies[r['cours_id']]))
            ChapterEvaluation(
              id: r['id']! as String,
              coursId: r['cours_id']! as String,
              classroomId: room,
              type: TypeEvaluationX.fromApiValue(r['type']! as String),
              title: r['titre'] as String?,
              date: DateTime.fromMillisecondsSinceEpoch(
                r['eval_date']! as int,
                isUtc: true,
              ),
            ),
    ];
  }

  static String _marks(int count) => List.filled(count, '?').join(', ');

  static List<Object?> _list(Object? raw) {
    if (raw is! String) return const [];
    try {
      final json = jsonDecode(raw);
      return json is List ? json : const [];
    } on FormatException {
      return const [];
    }
  }

  static Iterable<Map<String, Object?>> _maps(Object? raw) => _list(
    raw,
  ).whereType<Map<String, Object?>>().where((m) => m['id'] is String);
}
