import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';

typedef _R = ResultsWireRead;

/// La lecture du remplissage et de la relance (§1 et §4 du contrat, lot 2).
abstract final class ResultsFillingWire {
  static ResultsFilling filling(Object? raw) {
    final json = _R.map(raw);
    final head = _R.map(json['entete']);
    final sum = _R.map(json['synthese']);
    return ResultsFilling(
      stage: _stage(head),
      allClosed: _R.flag(head['toutCloture']),
      canRemind: _R.flag(head['relanceDisponible']),
      situationAt: _R.instant(head['situationAt']),
      counts: _counts(sum),
      classes: _R.integer(sum['classes']),
      ready: _R.integer(sum['pretes']),
      almost: _R.intOr(sum['presque'], 0),
      late: _R.intOr(sum['enRetard'], 0),
      levels: [for (final n in _R.list(json['niveaux'])) _level(_R.map(n))],
    );
  }

  static ResultsClassFilling classFilling(Object? raw) {
    final json = _R.map(raw);
    return ResultsClassFilling(
      classe: _classe(_R.map(json['classe'])),
      level: _R.textOrNull(json['niveau']) ?? '',
      stage: _stage(json),
      byCourse: [for (final c in _R.list(json['parCours'])) _course(_R.map(c))],
      byStudent: [
        for (final e in _R.list(json['parEleve']))
          ResultsStudentFill(
            student: _R.student(e),
            courses: [
              for (final c in _R.list(_R.map(e)['cours']))
                _R.textOrNull(_R.map(c)['libelle']) ?? '',
            ],
          ),
      ],
    );
  }

  static ResultsReminder reminder(Object? raw) {
    final json = _R.map(raw);
    return ResultsReminder(
      at: _R.instant(json['le']),
      results: [
        for (final r in _R.list(json['resultats']))
          (
            teacherId: _R.text(_R.map(r)['teacherId']),
            name: _R.textOrNull(_R.map(r)['nom']) ?? '',
            status: ResultsReminderStatus.fromWire(_R.map(r)['statut']),
          ),
      ],
    );
  }

  static ResultsFillStage _stage(WireJson json) => ResultsFillStage(
    cibleKey: _R.textOrNull(json['cibleKey']),
    code: _R.textOrNull(json['code']),
    label: _R.textOrNull(json['libelle']),
    exam: _R.flag(json['examen']),
  );

  static ResultsFillCounts _counts(WireJson json) => ResultsFillCounts(
    expected: _R.integer(json['attendues']),
    filled: _R.integer(json['renseignees']),
    percent: _R.intOrNull(json['pourcentage']),
    missing: _R.intOr(json['notesManquantes'], 0),
    emptyCourses: _R.intOr(json['coursVides'], 0),
    partialCourses: _R.intOr(json['coursIncomplets'], 0),
    incompleteStudents: _R.intOr(json['elevesIncomplets'], 0),
  );

  static ResultsLevelFill _level(WireJson json) => ResultsLevelFill(
    levelId: _R.text(json['levelId']),
    label: _R.textOrNull(json['libelle']) ?? '',
    cycleId: _R.textOrNull(json['cycleId']),
    classes: _R.intOr(json['classes'], 0),
    ready: _R.intOr(json['pretes'], 0),
    counts: _counts(json),
    lines: [for (final c in _R.list(json['lignes'])) _classe(_R.map(c))],
  );

  static ResultsClassFill _classe(WireJson json) {
    final reminder = _R.mapOrNull(json['relance']);
    return ResultsClassFill(
      classroomId: _R.text(json['classroomId']),
      name: _R.textOrNull(json['nom']) ?? '',
      students: _R.intOr(json['effectif'], 0),
      courses: _R.intOr(json['cours'], 0),
      state: ResultsFillState.fromWire(json['etat']),
      counts: _counts(json),
      missing: [
        for (final m in _R.list(json['manques']))
          ResultsMissingCourse(
            courseId: _R.text(_R.map(m)['coursId']),
            label: _R.textOrNull(_R.map(m)['libelle']) ?? '',
            students: _R.intOr(_R.map(m)['elevesSansNote'], 0),
            empty: _R.flag(_R.map(m)['vide']),
          ),
      ],
      reminder: reminder == null
          ? null
          : ResultsReminderTrace(
              at: _R.instant(reminder['le']),
              teachers: _R.intOr(reminder['enseignants'], 0),
            ),
    );
  }

  static ResultsCourseFill _course(WireJson json) {
    final teacher = _R.mapOrNull(json['enseignant']);
    return ResultsCourseFill(
      courseId: _R.text(json['coursId']),
      label: _R.textOrNull(json['libelle']) ?? '',
      teacherId: _R.textOrNull(teacher?['teacherId']),
      teacher: _R.textOrNull(teacher?['nom']),
      expected: _R.integer(json['attendues']),
      filled: _R.integer(json['renseignees']),
      empty: _R.flag(json['vide']),
      studentsWithout: [
        for (final e in _R.list(json['elevesSansNote'])) _R.student(e),
      ],
    );
  }
}
