import 'package:school_app_flutter/features/academics/domain/entities/sujet/remise_devoir.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/sujet/sujet_codecs.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';

typedef _Json = Map<dynamic, dynamic>;

/// Les réponses du serveur, lues à la main : une ligne illisible est écartée,
/// une réponse sans objet est une erreur du serveur.
abstract final class ClassEvaluationsWire {
  static ClassEvaluations classroom(Object? body) {
    final json = _object(body);
    final room = _object(json['classe']);
    final period = json['periode'];
    return ClassEvaluations(
      classroomId: _need(room.text('id')),
      name: _need(room.text('nom')),
      students: room.integer('effectif') ?? 0,
      average: room.decimal('moyenne'),
      graded: room.integer('notees') ?? 0,
      total: room.integer('total') ?? 0,
      periodLabel: period is Map ? period.text('libelle') : null,
      courses: _all(json['cours'], _course),
      inDifficulty: _all(json['eleves'], _inDifficulty),
      upcoming: _all(json['aVenir'], (u) {
        final courseId = u.text('coursId');
        final branch = u.text('branche');
        final line = _line(u);
        return courseId == null || branch == null || line == null
            ? null
            : (courseId: courseId, branch: branch, evaluation: line);
      }),
    );
  }

  static CourseEvaluations course(Object? body) {
    final json = _object(body);
    final c = _object(json['cours']);
    return CourseEvaluations(
      courseId: _need(c.text('id')),
      branch: _need(c.text('branche')),
      classroom: _room(c['classe']),
      teacher: _teacher(c['enseignant']),
      average: c.decimal('moyenne'),
      graded: c.integer('notees') ?? 0,
      total: c.integer('total') ?? 0,
      flagged: c.integer('signales') ?? 0,
      stopped: c.text('arreteLe') != null,
      periods: _all(json['periodes'], (p) {
        final id = p.text('id');
        final label = p.text('libelle');
        return id == null || label == null
            ? null
            : EvaluationPeriod(
                id: id,
                label: label,
                closed: p.text('statut') == 'CLOTUREE',
                exam: p.flag('examen') ?? false,
                current: p.flag('enCours') ?? false,
                evaluations: _all(p['evaluations'], _line),
              );
      }),
      students: _all(json['eleves'], _courseStudent),
    );
  }

  static EvaluationSheet evaluation(Object? body) {
    final json = _object(body);
    final publication = json['publication'];
    final compared = json['comparaison'];
    DateTime? published(String key) => publication is Map
        ? DateTime.tryParse(publication.text(key) ?? '')
        : null;
    return EvaluationSheet(
      line: _need(_line(json)),
      version: _need(json.integer('version')),
      courseId: _need(json.text('coursId')),
      branch: _need(json.text('branche')),
      classroom: _room(json['classe']),
      teacher: _teacher(json['enseignant']),
      period: json.text('periode'),
      minutes: json.integer('dureeMinutes'),
      chapters: _all(json['chapitres'], (c) => c.text('titre')),
      chapterIds: _all(json['chapitres'], (c) => c.text('id')),
      periodId: json.text('sousPeriodeId'),
      semesterId: json.text('periodeScolaireId'),
      delivery: json['type'] == 'DEVOIR'
          ? RemiseDevoir.fromJson(json.cast<String, dynamic>())
          : null,
      editable: json.flag('modifiable') ?? false,
      direction: DirectionTouch.fromJson(json['direction']),
      programme: json.texts('programme'),
      instructions: json.text('consignes'),
      questions: SujetCodecs.questionsFromJson(json['questions']),
      subjectPublished: published('sujet'),
      answersPublished: published('corrige'),
      marksPublished: published('notes'),
      results: _results(json['resultats']),
      comparedTo: compared is Map ? compared.text('titre') : null,
      students: _all(json['eleves'], (s) {
        final id = s.text('id');
        final name = s.text('nom');
        return id == null || name == null
            ? null
            : (
                id: id,
                name: name,
                sex: s.text('sexe'),
                points: s.decimal('points'),
                percent: s.decimal('pourcentage'),
                status: _status(s),
                delta: s.decimal('ecart'),
              );
      }),
      previousId: json.text('precedente'),
      nextId: json.text('suivante'),
    );
  }

  static CourseFollowUp? _course(_Json json) {
    final id = json.text('id');
    final branch = json.text('branche');
    if (id == null || branch == null) return null;
    return CourseFollowUp(
      id: id,
      branch: branch,
      teacher: _teacher(json['enseignant']),
      graded: json.integer('notees') ?? 0,
      total: json.integer('total') ?? 0,
      average: json.decimal('moyenne'),
      delta: json.decimal('ecart'),
      above50: json.integer('auDessus50') ?? 0,
      gradedStudents: json.integer('notesEleves') ?? 0,
      flagged: json.integer('signales') ?? 0,
      stopped: json.text('arreteLe') != null,
      latest: _all(json['dernieres'], _line),
    );
  }

  static StudentInDifficulty? _inDifficulty(_Json json) {
    final id = json.text('id');
    final name = json.text('nom');
    if (id == null || name == null) return null;
    return StudentInDifficulty(
      id: id,
      name: name,
      sex: json.text('sexe'),
      gradedCourses: json.integer('coursNotes') ?? 0,
      alerts: _all(json['cours'], (c) {
        final courseId = c.text('coursId');
        final branch = c.text('branche');
        return courseId == null || branch == null
            ? null
            : (
                courseId: courseId,
                branch: branch,
                percent: c.decimal('pourcentage'),
                reasons: _reasons(c),
                drop: c.decimal('baisse'),
                absences: c.integer('absences') ?? 0,
              );
      }),
    );
  }

  static CourseStudent? _courseStudent(_Json json) {
    final id = json.text('id');
    final name = json.text('nom');
    if (id == null || name == null) return null;
    final marks = _all(json['parEvaluation'], (m) {
      final evaluation = m.text('evaluationId');
      return evaluation == null
          ? null
          : MapEntry(evaluation, (
              percent: m.decimal('pourcentage'),
              status: _status(m),
            ));
    });
    return CourseStudent(
      id: id,
      name: name,
      sex: json.text('sexe'),
      rank: json.integer('rang'),
      percent: json.decimal('pourcentage'),
      reasons: _reasons(json),
      drop: json.decimal('baisse'),
      absences: json.integer('absences') ?? 0,
      marks: Map.fromEntries(marks),
    );
  }

  static EvaluationLine? _line(_Json json) {
    final id = json.text('id');
    final date = DateTime.tryParse(json.day('date') ?? '');
    if (id == null || date == null) return null;
    final publication = json['publication'];
    final results = json['resultats'];
    return EvaluationLine(
      id: id,
      type: TypeEvaluationX.fromApiValue(json.text('type')),
      title: json.text('titre'),
      date: date,
      maxPoints: json.decimal('maxPoints'),
      weight: json.integer('poids') ?? 1,
      // Une évaluation ouverte les compte dans ses résultats.
      marks:
          json.integer('notes') ??
          (results is Map ? results.integer('notes') : null) ??
          0,
      average: json.decimal('moyenne'),
      draft: json.flag('brouillon') ?? false,
      marksPublished:
          json.flag('notesPubliees') ??
          (publication is Map && publication.text('notes') != null),
    );
  }

  static EvaluationResults? _results(Object? raw) {
    if (raw is! Map) return null;
    final average = raw.decimal('moyenne');
    final min = raw.decimal('min');
    final max = raw.decimal('max');
    final buckets = raw['tranches'];
    if (average == null || min == null || max == null) return null;
    return (
      marks: raw.integer('notes') ?? 0,
      average: average,
      min: min,
      max: max,
      below50: raw.integer('sous50') ?? 0,
      from50to69: raw.integer('de50a69') ?? 0,
      from70: raw.integer('des70') ?? 0,
      buckets: [
        if (buckets is List)
          for (final b in buckets) b is num ? b.toInt() : 0,
      ],
    );
  }

  static StatutNote? _status(_Json json) {
    final value = json.text('statut');
    return value == null ? null : StatutNoteX.fromApiValue(value);
  }

  /// Un motif que cette version ne connaît pas est ignoré.
  static Set<AlertReason> _reasons(_Json json) => {
    for (final reason in json.texts('motifs'))
      ?switch (reason) {
        'SOUS_50' => AlertReason.below50,
        'BAISSE' => AlertReason.drop,
        'ABSENCES' => AlertReason.absences,
        _ => null,
      },
  };

  static EvaluationTeacher? _teacher(Object? raw) {
    final id = raw is Map ? raw.text('id') : null;
    final name = raw is Map ? raw.text('nom') : null;
    return raw is! Map || id == null || name == null
        ? null
        : (id: id, name: name, sex: raw.text('sexe'));
  }

  static ClassroomRef _room(Object? raw) {
    final json = _object(raw);
    return (
      id: _need(json.text('id')),
      name: _need(json.text('nom')),
      students: json.integer('effectif') ?? 0,
    );
  }

  static _Json _object(Object? raw) =>
      raw is Map ? raw : throw const FormatException('Objet attendu');

  static T _need<T>(T? value) =>
      value ?? (throw const FormatException('Champ indispensable absent'));

  static List<T> _all<T>(Object? raw, T? Function(_Json json) read) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map) ?read(item),
  ];
}

extension on _Json {
  double? decimal(String key) {
    final value = this[key];
    return value is num ? value.toDouble() : null;
  }
}
