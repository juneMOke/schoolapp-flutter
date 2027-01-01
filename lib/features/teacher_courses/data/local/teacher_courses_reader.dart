import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_pull_handlers.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/class_progress.dart'
    as calc;
import 'package:sqflite_common/sqlite_api.dart';

typedef _Row = Map<String, Object?>;

/// Compose les cours de l'enseignant à partir de la tablette : programme,
/// journal et marques, avec l'avancement calculé comme au serveur.
class TeacherCoursesReader {
  final Database _db;
  final String? Function() _uid;

  const TeacherCoursesReader(this._db, {required String? Function() uid})
    : _uid = uid;

  /// Le flux du journal, nommé ici pour ne pas dépendre de son module.
  static const _journalResource = 'academics_journal';

  /// [only] : ce cours seulement.
  Future<TeacherCourses> read({required DateTime today, String? only}) async {
    final owner = ownerKey(_uid());
    final classes = await _classes(owner);
    final programmes = await _db.query(
      TeacherProgrammeTables.programme,
      where: 'owner_uid = ?',
      whereArgs: [owner],
    );
    if (programmes.isEmpty) {
      final synced = await SyncMetaDao(
        _db,
      ).getSyncedAt(scopedResource(kTeacherProgrammesResource, _uid()));
      return TeacherCourses(
        awaitingFirstPull: classes.isNotEmpty && synced == null,
      );
    }
    final ready = {
      for (final r in await _db.query(
        TeacherProgrammeTables.version,
        columns: ['lecon_id', 'blocs_json'],
        where: 'owner_uid = ?',
        whereArgs: [owner],
      ))
        if (_list(r['blocs_json']).isNotEmpty) r['lecon_id']! as String,
    };
    final tones = <String, int>{};
    for (final c in classes) {
      tones.putIfAbsent(c['classroom_id']! as String, () => tones.length);
    }
    final followed = await _followedCourses();
    final courses = [
      for (final p in programmes)
        if (only == null || p['id'] == only)
          ?await _course(
            p,
            owner: owner,
            today: today,
            classes: classes,
            tones: tones,
            ready: ready,
            followed: followed,
          ),
    ];
    int rankOf(TeacherCourse c) =>
        c.programme.classes.map(c.toneOf).reduce((a, b) => a < b ? a : b);
    courses.sort((a, b) {
      final byClass = rankOf(a).compareTo(rankOf(b));
      return byClass != 0
          ? byClass
          : a.programme.summary.subject.compareTo(b.programme.summary.subject);
    });
    return TeacherCourses(courses: courses);
  }

  /// Ses cours et leurs classes, dans l'ordre (cycle, niveau, nom) qui fixe
  /// la couleur de chaque classe.
  Future<List<_Row>> _classes(String owner) => _db.rawQuery(
    '''
    SELECT co.id AS cours_id, co.ligne_bareme_id, co.teacher_id,
           c.id AS classroom_id, c.name, c.total_count,
           l.id AS level_id, l.name AS level_name, l.level_group_id
    FROM ref_cours co
    JOIN ref_classrooms c ON c.id = co.classroom_id
    JOIN ref_school_levels l ON l.id = c.school_level_id
    LEFT JOIN ref_school_level_groups g ON g.id = l.level_group_id
    WHERE co.owner_uid = ?
    ORDER BY g.display_order, l.display_order, c.name
  ''',
    [owner],
  );

  /// Les cours dont le journal **et** les marques sont descendus au moins une
  /// fois : avant, une classe paraîtrait en retard à tort.
  Future<Set<String>> _followedCourses() async {
    Future<Set<String>> pulled(String prefix) async => {
      for (final r in await _db.query(
        SyncMetaDao.table,
        columns: ['resource'],
        where: 'synced_at IS NOT NULL AND substr(resource, 1, ?) = ?',
        whereArgs: [prefix.length + 1, '$prefix:'],
      ))
        (r['resource']! as String).substring(prefix.length + 1),
    };
    return (await pulled(
      _journalResource,
    )).intersection(await pulled(kLeconSuivisResourcePrefix));
  }

  Future<TeacherCourse?> _course(
    _Row row, {
    required String owner,
    required DateTime today,
    required List<_Row> classes,
    required Map<String, int> tones,
    required Set<String> ready,
    required Set<String> followed,
  }) async {
    final coursIds = {
      for (final id in _list(row['cours_ids_json'])) id as String,
    };
    final mine = [
      for (final c in classes)
        if (coursIds.contains(c['cours_id'])) c,
    ];
    // Ses classes ne sont pas encore descendues, ou lui ont été retirées.
    if (mine.isEmpty) return null;
    final branches = [
      for (final b in _maps(row['sous_branches_json']))
        ProgrammeBranch(
          id: b['ligneBaremeId']! as String,
          name: b['nom']! as String,
        ),
    ];
    final year = row['academic_year_id']! as String;
    final periods = await _periods(
      owner,
      year: year,
      group: mine.first['level_group_id'] as String?,
      branchId: branches.firstOrNull?.id,
    );
    final chapters = await _chapters(
      owner,
      programmeId: row['id']! as String,
      coursIds: {for (final c in mine) c['cours_id']! as String},
      periods: periods,
    );
    final yearEnd = await _yearEnd(year);
    final sessions = await _sessions(coursIds, chapters);
    final marks = await _marks(coursIds);
    final rooms = {
      for (final c in mine)
        c['classroom_id']! as String: ProgrammeClass(
          id: c['classroom_id']! as String,
          name: c['name']! as String,
          students: (c['total_count'] as int?) ?? 0,
        ),
    };
    final progress = {
      for (final room in rooms.values)
        room.id: _progress(
          room,
          today: today,
          yearEnd: yearEnd,
          periods: periods,
          chapters: chapters,
          sessions: sessions,
          marks: marks,
          cours: {
            for (final c in mine)
              if (c['classroom_id'] == room.id) c['cours_id']! as String,
          },
          followed: followed,
        ),
    };
    final teachers = {for (final c in mine) ?c['teacher_id'] as String?};
    return TeacherCourse(
      yearId: year,
      programme: ProgrammeDetail(
        summary: ProgrammeSummary(
          id: row['id']! as String,
          subject: row['matiere']! as String,
          chapters: chapters.length,
          lessons: chapters.fold(0, (n, c) => n + c.lessons.length),
          classes: [for (final p in progress.values) p.overview],
        ),
        revision: 0,
        levelId: row['school_level_id'] as String?,
        levelName: mine.first['level_name']! as String,
        classes: [...rooms.values],
        branches: branches,
        periods: periods,
        chapters: [for (final c in chapters) c.toEntity(progress, marks)],
        lastChange: _change(row['changement_json']),
      ),
      courses: [
        for (final c in mine)
          (
            coursId: c['cours_id']! as String,
            classroomId: c['classroom_id']! as String,
            branchId: c['ligne_bareme_id']! as String,
          ),
      ],
      classChapters: {for (final c in chapters) c.id: c.classChapters},
      readyLessons: ready,
      mine: {
        for (final c in chapters)
          if (!c.ofSchool &&
              (c.authorId == null || teachers.contains(c.authorId)))
            c.id,
      },
      unsent: {
        for (final c in chapters)
          if (c.sync.state != RecordSyncState.synced) c.id: c.sync,
      },
      tones: tones,
    );
  }

  /// Toutes les sous-périodes du cycle pour l'année, nommées par la grille.
  Future<List<ProgrammePeriod>> _periods(
    String owner, {
    required String year,
    required String? group,
    required String? branchId,
  }) async {
    final motif = (await _db.rawQuery(
      '''
      SELECT g.intitule_sous_periode, g.intitule_court_sous_periode
      FROM ref_ligne_bareme b
      JOIN ref_grille g ON g.id = b.grille_id AND g.owner_uid = b.owner_uid
      WHERE b.id = ? AND b.owner_uid = ?
    ''',
      [branchId ?? '', owner],
    )).firstOrNull;
    final rows = await _db.rawQuery(
      '''
      SELECT s.id, s.rang, s.statut, s.start_date, s.end_date
      FROM ref_sous_periode s
      JOIN ref_periode p
        ON p.id = s.periode_scolaire_id AND p.owner_uid = s.owner_uid
      WHERE s.owner_uid = ? AND p.academic_year_id = ?
        AND p.school_level_group_id = ?
      ORDER BY p.ordre, s.ordre
    ''',
      [owner, year, group ?? ''],
    );
    return [
      for (final (i, r) in rows.indexed)
        ProgrammePeriod(
          id: r['id']! as String,
          rank: i + 1,
          name: motif == null
              ? null
              : IntituleColonne.fromMotifs(
                  motif['intitule_sous_periode'] as String?,
                  motif['intitule_court_sous_periode'] as String?,
                  (r['rang'] as int?) ?? i + 1,
                )?.libelle,
          start: _day(r['start_date']),
          end: _day(r['end_date']),
          closed:
              StatutPeriodeX.fromApiValue(r['statut'] as String?) ==
              StatutPeriode.cloturee,
        ),
    ];
  }

  /// Par période, puis dans l'ordre de l'école ; sans période, à la fin.
  Future<List<_Chapter>> _chapters(
    String owner, {
    required String programmeId,
    required Set<String> coursIds,
    required List<ProgrammePeriod> periods,
  }) async {
    final rank = {for (final p in periods) p.id: p.rank};
    final chapters = [
      for (final r in await _db.query(
        TeacherProgrammeTables.chapitre,
        where: 'owner_uid = ? AND programme_id = ? AND deleted_at IS NULL',
        whereArgs: [owner, programmeId],
        orderBy: 'ordre, titre',
      ))
        _Chapter.of(r, coursIds),
    ];
    int of(_Chapter c) => rank[c.periodId] ?? periods.length + 1;
    final order = {for (final (i, c) in chapters.indexed) c.id: i};
    return chapters..sort((a, b) {
      final byPeriod = of(a).compareTo(of(b));
      return byPeriod != 0 ? byPeriod : order[a.id]!.compareTo(order[b.id]!);
    });
  }

  Future<DateTime?> _yearEnd(String yearId) async => _day(
    (await _db.query(
      'ref_academic_years',
      columns: ['end_date'],
      where: 'id = ?',
      whereArgs: [yearId],
    )).firstOrNull?['end_date'],
  );

  /// Par cours, les séances du journal qui citent un chapitre du programme.
  Future<Map<String, List<calc.ProgressSession>>> _sessions(
    Set<String> coursIds,
    List<_Chapter> chapters,
  ) async {
    final common = {
      for (final c in chapters)
        for (final id in c.classChapters.values) id: c.id,
    };
    final sessions = <String, List<calc.ProgressSession>>{};
    for (final r in await _db.rawQuery(
      '''
      SELECT j.cours_id, j.date_seance, j.chapitre_id, j.lecon_id,
             j.lecon_terminee, t.slot_order
      FROM journal_seance j
      LEFT JOIN ref_time_slots t ON t.id = j.time_slot_id
      WHERE j.chapitre_id IS NOT NULL AND j.cours_id IN (${_marksOf(coursIds)})
      ORDER BY j.id
    ''',
      [...coursIds],
    )) {
      final date = _day(r['date_seance']);
      if (date == null) continue;
      (sessions[r['cours_id']! as String] ??= []).add((
        date: date,
        slotRank: (r['slot_order'] as int?) ?? 0,
        chapterId: common[r['chapitre_id']],
        lessonId: r['lecon_id'] as String?,
        finished: r['lecon_terminee'] == 1,
      ));
    }
    return sessions;
  }

  Future<List<_Mark>> _marks(Set<String> coursIds) async => [
    for (final r in await _db.query(
      TeacherProgrammeTables.suivi,
      where: 'cours_id IN (${_marksOf(coursIds)})',
      whereArgs: [...coursIds],
    ))
      (
        coursId: r['cours_id']! as String,
        lessonId: r['lecon_id']! as String,
        doneBeforeV2: r['faite_avant_v2'] == 1,
        skipped: r['non_traitee'] == 1 && r['decision'] != 'REPRISE_DEMANDEE',
        reason: r['motif'] as String?,
      ),
  ];

  static _RoomProgress _progress(
    ProgrammeClass room, {
    required DateTime today,
    required DateTime? yearEnd,
    required List<ProgrammePeriod> periods,
    required List<_Chapter> chapters,
    required Map<String, List<calc.ProgressSession>> sessions,
    required List<_Mark> marks,
    required Set<String> cours,
    required Set<String> followed,
  }) {
    final seen = calc.ClassProgress.compute(
      today: today,
      studentCount: room.students,
      // Suivi pas encore descendu : aucun repère, donc aucun faux retard.
      yearEnd: cours.every(followed.contains) ? yearEnd : null,
      periods: [
        for (final p in periods) (id: p.id, start: p.start, end: p.end),
      ],
      chapters: [
        for (final c in chapters)
          if (c.classChapters.keys.any(cours.contains))
            (
              id: c.id,
              periodId: c.periodId,
              lessonIds: [for (final l in c.lessons) l.id],
            ),
      ],
      marks: [
        for (final m in marks)
          if (cours.contains(m.coursId))
            (
              lessonId: m.lessonId,
              doneBeforeV2: m.doneBeforeV2,
              skipped: m.skipped,
            ),
      ],
      sessions: [for (final id in cours) ...?sessions[id]],
    );
    return (
      cours: cours,
      calculated: seen,
      overview: ClassProgress(
        classroomId: room.id,
        seen: seen.seenPercent,
        expected: seen.expectedPercent,
        late: seen.isLate,
        started: seen.isStarted,
        lessonsDone: seen.doneCount,
        lessonsCounted: seen.countedCount,
        currentChapterId: seen.position?.chapterId,
        currentLessonId: seen.position?.lessonId,
      ),
    );
  }

  static OrderChange? _change(Object? raw) {
    final json = _decode(raw);
    if (json is! Map) return null;
    final at = DateTime.tryParse(json.text('le') ?? '');
    return at == null
        ? null
        : OrderChange(
            at: at,
            by: json.text('par'),
            message: json.text('message'),
          );
  }

  static String _marksOf(Set<String> ids) =>
      List.filled(ids.length, '?').join(', ');

  /// Le jour civil d'une date rangée, quelle que soit sa forme.
  static DateTime? _day(Object? raw) => raw is String && raw.length >= 10
      ? DateTime.tryParse(raw.substring(0, 10))
      : null;
}

Object? _decode(Object? raw) {
  if (raw is! String) return null;
  try {
    return jsonDecode(raw);
  } on FormatException {
    return null;
  }
}

List<Object?> _list(Object? raw) => switch (_decode(raw)) {
  final List<Object?> list => list,
  _ => const [],
};

Iterable<Map<dynamic, dynamic>> _maps(Object? raw) =>
    _list(raw).whereType<Map<dynamic, dynamic>>();

typedef _Mark = ({
  String coursId,
  String lessonId,
  bool doneBeforeV2,
  bool skipped,
  String? reason,
});

typedef _RoomProgress = ({
  Set<String> cours,
  calc.ClassProgress calculated,
  ClassProgress overview,
});

class _Chapter {
  final String id;
  final String branchId;
  final String title;
  final String? periodId;
  final bool ofSchool;
  final String? authorId;
  final String? authorName;
  final Map<String, String> classChapters;
  final List<({String id, String title, String? goal, String? code})> lessons;
  final ChapterSync sync;

  const _Chapter({
    required this.id,
    required this.branchId,
    required this.title,
    required this.periodId,
    required this.ofSchool,
    required this.authorId,
    required this.authorName,
    required this.classChapters,
    required this.lessons,
    required this.sync,
  });

  factory _Chapter.of(_Row r, Set<String> coursIds) => _Chapter(
    id: r['id']! as String,
    branchId: r['ligne_bareme_id']! as String,
    title: r['titre']! as String,
    periodId: r['sous_periode_id'] as String?,
    ofSchool: r['de_l_ecole'] == 1,
    authorId: r['auteur_id'] as String?,
    authorName: r['auteur_nom'] as String?,
    classChapters: {
      for (final e in _maps(r['exemplaires_json']))
        if (coursIds.contains(e['coursId']))
          e['coursId'] as String: e['chapitreId'] as String,
    },
    lessons: [
      for (final l in _maps(r['lecons_json']))
        (
          id: l['id'] as String,
          title: l['titre'] as String,
          goal: l.text('objectif'),
          code: l.text('code'),
        ),
    ],
    sync: (
      state: RecordSyncState.fromDb(r['sync_status'] as String?),
      code: r['sync_error_code'] as String?,
    ),
  );

  ProgrammeChapter toEntity(
    Map<String, _RoomProgress> progress,
    List<_Mark> marks,
  ) {
    final rooms = {
      for (final MapEntry(:key, :value) in progress.entries)
        if (value.calculated.chapters[id] case final state?)
          key: (state: state, progress: value),
    };
    return ProgrammeChapter(
      id: id,
      branchId: branchId,
      title: title,
      periodId: periodId,
      ofSchool: ofSchool,
      author: ofSchool || authorName == null
          ? null
          : ProgrammeTeacher(id: authorId ?? '', name: authorName!),
      startedIn: [
        for (final MapEntry(:key, :value) in rooms.entries)
          if (value.state != calc.ChapterState.upcoming) key,
      ],
      states: {
        for (final MapEntry(:key, :value) in rooms.entries)
          key: switch (value.state) {
            calc.ChapterState.finished => ChapterProgress.done,
            calc.ChapterState.ongoing => ChapterProgress.ongoing,
            calc.ChapterState.upcoming => ChapterProgress.coming,
          },
      },
      lessons: [
        for (final l in lessons)
          ProgrammeLesson(
            id: l.id,
            title: l.title,
            goal: l.goal,
            code: l.code,
            states: {
              for (final MapEntry(:key, :value) in rooms.entries)
                key: _lessonState(l.id, value.progress, marks),
            },
          ),
      ],
    );
  }

  static LessonState _lessonState(
    String lessonId,
    _RoomProgress room,
    List<_Mark> marks,
  ) => switch (room.calculated.lessons[lessonId]!.state) {
    calc.LessonState.done => LessonState(
      LessonProgress.done,
      doneOn: room.calculated.lessons[lessonId]!.doneOn,
    ),
    calc.LessonState.ongoing => const LessonState(LessonProgress.ongoing),
    calc.LessonState.upcoming => const LessonState(LessonProgress.coming),
    calc.LessonState.skipped => LessonState(
      LessonProgress.untreated,
      reason: marks
          .where(
            (m) => m.lessonId == lessonId && room.cours.contains(m.coursId),
          )
          .firstOrNull
          ?.reason,
    ),
  };
}
