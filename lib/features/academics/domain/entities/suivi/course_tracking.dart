import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/moyenne_eleve.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';

/// Les notes d'un élève sur une période : comptées dans sa moyenne, absences
/// justifiées qui ne comptent pas, épreuves passées en tout.
typedef StudentTally = ({int counted, int excused, int expected});

/// Une colonne de notes du cours : une sous-période, ou l'examen d'une période
/// scolaire.
class CoursePeriod extends Equatable {
  /// Id de la sous-période, ou de la période scolaire pour un examen.
  final String id;
  final bool isExam;

  /// Rang dans l'année pour une période (la 1re du 2e semestre est la 3e) ;
  /// celui du semestre pour un examen.
  final int ordre;

  /// Le nom donné par la grille de l'école ; nul d'un serveur plus ancien.
  final IntituleColonne? intitule;
  final bool closed;
  final DateTime? start;
  final DateTime? end;

  /// Moyenne de classe en pourcentage, règle du serveur.
  final double? average;
  final int gradedStudents;
  final int above50;
  final List<MoyenneEleve> students;
  final List<TrackedEvaluation> evaluations;

  const CoursePeriod({
    required this.id,
    required this.isExam,
    required this.ordre,
    required this.closed,
    this.intitule,
    this.start,
    this.end,
    this.average,
    this.gradedStudents = 0,
    this.above50 = 0,
    this.students = const [],
    this.evaluations = const [],
  });

  /// Les épreuves passées : ce que la saisie de la période attend. Une épreuve
  /// à venir ne fait pas baisser l'avancement.
  Iterable<TrackedEvaluation> _dueOn(DateTime today) => evaluations.where(
    (e) =>
        e.rejectionCode == null &&
        (e.marks.entered > 0 || e.daysFrom(today) <= 0),
  );

  int enteredOn(DateTime today) =>
      _dueOn(today).fold(0, (sum, e) => sum + e.marks.entered);

  int expectedOn(DateTime today) =>
      _dueOn(today).fold(0, (sum, e) => sum + e.marks.expected);

  /// Ce qui compte dans la moyenne d'un élève, parmi les épreuves passées.
  StudentTally tallyOf(String studentId, DateTime today) {
    var counted = 0;
    var excused = 0;
    var expected = 0;
    for (final e in _dueOn(today)) {
      expected++;
      switch (e.statuts[studentId]) {
        case StatutNote.notee || StatutNote.absentNonJustifie:
          counted++;
        case StatutNote.absentJustifie:
          excused++;
        case StatutNote.enAttente || StatutNote.unknown || null:
          break;
      }
    }
    return (counted: counted, excused: excused, expected: expected);
  }

  int todoOn(DateTime today) =>
      evaluations.where((e) => e.isTodoOn(today)).length;

  /// « Définitive » : la période est clôturée et plus une note ne manque.
  bool isFinalOn(DateTime today) =>
      closed && enteredOn(today) >= expectedOn(today);

  bool hasStartedOn(DateTime today) {
    final start = this.start;
    return start == null ||
        !start.isAfter(DateTime.utc(today.year, today.month, today.day));
  }

  @override
  List<Object?> get props => [
    id,
    isExam,
    ordre,
    intitule,
    closed,
    start,
    end,
    average,
    gradedStudents,
    above50,
    students,
    evaluations,
  ];
}

/// Une période scolaire (semestre, trimestre) et ses colonnes, l'examen en
/// dernier s'il existe.
class CourseSemester extends Equatable {
  final String id;
  final int ordre;
  final bool closed;
  final List<CoursePeriod> periods;

  const CourseSemester({
    required this.id,
    required this.ordre,
    required this.closed,
    required this.periods,
  });

  @override
  List<Object?> get props => [id, ordre, closed, periods];
}

/// Un cours de l'enseignant : une branche dans une classe, avec toutes ses
/// évaluations.
class CourseTracking extends Equatable {
  final String coursId;
  final String classroomId;

  /// « 7e CTEB A ».
  final String className;

  final String? room;

  /// Niveau de la classe (« 7e ») : un même sujet se donne dans un niveau.
  final String? levelCode;

  /// Rang de la classe parmi celles de l'enseignant : il fixe sa couleur, la
  /// même sur tous les écrans du module.
  final int toneIndex;
  final String branche;
  final int students;
  final List<CourseSemester> semesters;

  /// Le détail v1 : plafonds, chapitres et règles de création.
  final CoursNotationDetail detail;

  const CourseTracking({
    required this.coursId,
    required this.classroomId,
    required this.className,
    required this.toneIndex,
    required this.branche,
    required this.students,
    required this.semesters,
    required this.detail,
    this.room,
    this.levelCode,
  });

  /// Arrêté par la direction : ses évaluations et ses notes sont en lecture.
  bool get stopped => detail.arreteLe != null;

  Iterable<CoursePeriod> get periods => semesters.expand((s) => s.periods);

  Iterable<TrackedEvaluation> get evaluations =>
      periods.expand((p) => p.evaluations);

  /// Le même enseignement dans une autre classe : même branche, même niveau et
  /// mêmes périodes. Le sujet d'ici peut s'y donner.
  bool isParallelTo(CourseTracking other) =>
      other.coursId != coursId &&
      !other.stopped &&
      levelCode != null &&
      other.levelCode == levelCode &&
      other.branche == branche &&
      other.semesters.map((s) => s.id).join() ==
          semesters.map((s) => s.id).join();

  /// Les chapitres au programme d'une évaluation, dans l'ordre du cours.
  List<String> chapterTitlesOf(TrackedEvaluation eval) => [
    for (final c in detail.chapitresDisponibles)
      if (eval.chapitreIds.contains(c.id)) c.titre,
  ];

  int todoOn(DateTime today) =>
      evaluations.where((e) => e.isTodoOn(today)).length;

  /// La prochaine épreuve, aujourd'hui compris.
  TrackedEvaluation? nextOn(DateTime today) {
    final coming = evaluations.where((e) => e.isComingOn(today)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return coming.firstOrNull;
  }

  /// La période en cours : celle dont les dates couvrent [today], sinon la
  /// dernière commencée et encore ouverte, sinon la première ouverte. Jamais un
  /// examen, sauf si le cours n'a que cela.
  CoursePeriod? currentOn(DateTime today) {
    final day = DateTime.utc(today.year, today.month, today.day);
    final all = periods.where((p) => !p.isExam).toList();
    if (all.isEmpty) return periods.firstOrNull;
    final open = all.where((p) => !p.closed);
    return open
            .where(
              (p) =>
                  p.start != null &&
                  p.end != null &&
                  !day.isBefore(p.start!) &&
                  !day.isAfter(p.end!),
            )
            .firstOrNull ??
        open.where((p) => p.start != null && p.hasStartedOn(day)).lastOrNull ??
        open.firstOrNull ??
        all.last;
  }

  CourseSemester? semesterOf(String periodId, {required bool exam}) => semesters
      .where((s) => s.periods.any((p) => p.id == periodId && p.isExam == exam))
      .firstOrNull;

  @override
  List<Object?> get props => [
    coursId,
    classroomId,
    className,
    room,
    levelCode,
    toneIndex,
    branche,
    students,
    semesters,
    detail,
  ];
}
