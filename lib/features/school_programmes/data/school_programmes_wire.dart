import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';

/// Les réponses de `/academics/programmes`, lues à la main : une ligne
/// illisible est écartée, une réponse sans objet est une erreur du serveur.
abstract final class SchoolProgrammesWire {
  static ProgrammesOverview overview(Object? body) {
    final json = _object(body);
    return ProgrammesOverview(
      levelId: json.text('schoolLevelId'),
      levels: _all(json['niveaux'], (raw) {
        final id = raw.text('id');
        final name = raw.text('nom');
        return id == null || name == null
            ? null
            : ProgrammeLevel(id: id, name: name);
      }),
      classes: _classes(json['classes']),
      programmes: _all(json['programmes'], _summary),
    );
  }

  static ProgrammeDetail detail(Object? body) {
    final json = _object(body);
    final summary = _summary(json);
    final revision = json.integer('revision');
    if (summary == null || revision == null) {
      throw const FormatException('Programme illisible');
    }
    final change = json['dernierChangement'];
    return ProgrammeDetail(
      summary: summary,
      revision: revision,
      levelId: json.text('schoolLevelId'),
      levelName: json.text('niveau') ?? '',
      classes: _classes(json['classes']),
      branches: _all(json['sousBranches'], (raw) {
        final id = raw.text('ligneBaremeId');
        final name = raw.text('nom');
        return id == null || name == null
            ? null
            : ProgrammeBranch(id: id, name: name);
      }),
      periods: _all(json['periodes'], _period)
        ..sort((a, b) => a.rank.compareTo(b.rank)),
      chapters: _all(json['chapitres'], _chapter),
      lastChange: change is Map ? _change(change) : null,
    );
  }

  static List<OrderChange> changes(Object? body) =>
      _all(_object(body)['changements'], _change);

  static UntreatedLessons untreated(Object? body) {
    final json = _object(body);
    return (
      waiting: _all(json['aVoir'], _untreated),
      seen: _all(json['dejaVues'], _untreated),
    );
  }

  static UntreatedLesson untreatedLesson(Object? body) =>
      _untreated(_object(body)) ??
      (throw const FormatException('Leçon illisible'));

  static Map<String, Object?> chapterBody(int revision, ChapterDraft draft) => {
    'revision': revision,
    'ligneBaremeId': draft.branchId,
    'titre': draft.title,
    'sousPeriodeId': draft.periodId,
    'lecons': [
      for (final l in draft.lessons)
        {'id': ?l.id, 'titre': l.title, 'objectif': l.goal, 'code': l.code},
    ],
  };

  static Map<dynamic, dynamic> _object(Object? body) =>
      body is Map ? body : throw const FormatException('Réponse illisible');

  static List<T> _all<T>(
    Object? raw,
    T? Function(Map<dynamic, dynamic>) read,
  ) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map) ?read(item),
  ];

  static List<ProgrammeClass> _classes(Object? raw) => _all(raw, (json) {
    final id = json.text('id');
    final name = json.text('nom');
    return id == null || name == null
        ? null
        : ProgrammeClass(
            id: id,
            name: name,
            students: json.integer('effectif') ?? 0,
          );
  });

  static ProgrammeTeacher? _teacher(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final name = raw.text('nom');
    return id == null || name == null
        ? null
        : ProgrammeTeacher(id: id, name: name);
  }

  static ProgrammeSummary? _summary(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final subject = json.text('matiere');
    if (id == null || subject == null) return null;
    // Le détail porte la liste des chapitres là où la liste porte leur nombre.
    final chapters = json['chapitres'];
    return ProgrammeSummary(
      id: id,
      subject: subject,
      domain: json.text('domaine'),
      chapters: chapters is List
          ? chapters.length
          : json.integer('chapitres') ?? 0,
      lessons: chapters is List
          ? chapters.fold(0, (sum, c) {
              final lessons = c is Map ? c['lecons'] : null;
              return sum + (lessons is List ? lessons.length : 0);
            })
          : json.integer('lecons') ?? 0,
      untreated: json.integer('nonTraiteesAVoir') ?? 0,
      classes: _all(json['parClasse'], _progress),
    );
  }

  static ClassProgress? _progress(Map<dynamic, dynamic> json) {
    final id = json.text('classroomId');
    if (id == null) return null;
    final current = json['enCours'];
    final teachers = <String, ProgrammeTeacher>{
      if (json['enseignants'] case final List<dynamic> raw)
        for (final teacher in raw.map(_teacher).nonNulls) teacher.id: teacher,
    };
    return ClassProgress(
      classroomId: id,
      seen: json.integer('vu'),
      expected: json.integer('attendu'),
      late: json.flag('enRetard') ?? false,
      started: json.flag('commence') ?? false,
      lessonsDone: json.integer('leconsFaites') ?? 0,
      lessonsCounted: json.integer('leconsComptees') ?? 0,
      currentChapterId: current is Map ? current.text('chapitreId') : null,
      currentLessonId: current is Map ? current.text('leconId') : null,
      teachers: [...teachers.values],
    );
  }

  static ProgrammePeriod? _period(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final rank = json.integer('ordre');
    if (id == null || rank == null) return null;
    return ProgrammePeriod(
      id: id,
      rank: rank,
      name: json.text('libelle'),
      start: DateTime.tryParse(json.day('debut') ?? ''),
      end: DateTime.tryParse(json.day('fin') ?? ''),
      closed: json.flag('cloturee') ?? false,
    );
  }

  static ProgrammeChapter? _chapter(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    final branch = json.text('ligneBaremeId');
    if (id == null || branch == null) return null;
    return ProgrammeChapter(
      id: id,
      branchId: branch,
      title: json.text('titre') ?? '',
      periodId: json.text('sousPeriodeId'),
      author: _teacher(json['auteur']),
      ofSchool: json.text('origine') != 'ENSEIGNANT',
      lessons: _all(json['lecons'], _lesson),
      startedIn: json.texts('commenceEn'),
      states: {
        for (final (classroom, raw) in _states(json['etats']))
          classroom: switch (raw.text('etat')) {
            'TERMINE' => ChapterProgress.done,
            'EN_COURS' => ChapterProgress.ongoing,
            _ => ChapterProgress.coming,
          },
      },
    );
  }

  static ProgrammeLesson? _lesson(Map<dynamic, dynamic> json) {
    final id = json.text('id');
    if (id == null) return null;
    return ProgrammeLesson(
      id: id,
      title: json.text('titre') ?? '',
      goal: json.text('objectif'),
      code: json.text('code'),
      states: {
        for (final (classroom, raw) in _states(json['etats']))
          classroom: LessonState(switch (raw.text('etat')) {
            'FAITE' => LessonProgress.done,
            'NON_TRAITEE' => LessonProgress.untreated,
            'EN_COURS' => LessonProgress.ongoing,
            _ => LessonProgress.coming,
          }, reason: raw.text('motif')),
      },
    );
  }

  static List<(String, Map<dynamic, dynamic>)> _states(Object? raw) =>
      _all(raw, (json) {
        final id = json.text('classroomId');
        return id == null ? null : (id, json);
      });

  static OrderChange? _change(Map<dynamic, dynamic> json) {
    final at = DateTime.tryParse(json.instant('le') ?? '');
    return at == null
        ? null
        : OrderChange(
            at: at,
            by: json.text('par'),
            message: json.text('message'),
          );
  }

  static UntreatedLesson? _untreated(Map<dynamic, dynamic> json) {
    final lesson = json.text('leconId');
    final course = json.text('coursId');
    if (lesson == null || course == null) return null;
    return UntreatedLesson(
      lessonId: lesson,
      courseId: course,
      lessonTitle: json.text('leconTitre') ?? '',
      chapterTitle: json.text('chapitreTitre') ?? '',
      chapterRank: json.integer('chapitreRang'),
      subject: json.text('matiere') ?? '',
      className: json.text('classe') ?? '',
      teacher: _teacher(json['enseignant'])?.name,
      reason: json.text('motif') ?? '',
      markedAt: DateTime.tryParse(json.instant('marqueeLe') ?? ''),
      decision: UntreatedDecision.fromWire(json.text('decision')),
    );
  }
}
