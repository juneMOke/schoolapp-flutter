import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/remise_devoir.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';

/// Les notes d'une évaluation, résumées en pourcentage.
typedef EvaluationResults = ({
  int marks,
  double average,
  double min,
  double max,
  int below50,
  int from50to69,
  int from70,

  /// Dix tranches de 10 %.
  List<int> buckets,
});

typedef SheetStudent = ({
  String id,
  String name,
  String? sex,
  double? points,
  double? percent,
  StatutNote? status,

  /// Contre l'évaluation notée précédente du cours, en points de pourcentage.
  double? delta,
});

/// Une évaluation ouverte par la direction.
class EvaluationSheet extends Equatable {
  final EvaluationLine line;
  final int version;
  final String courseId;
  final String branch;
  final ClassroomRef classroom;
  final EvaluationTeacher? teacher;
  final String? period;
  final int? minutes;
  final List<String> chapters;
  final List<String> chapterIds;

  /// Une sous-période, ou une période scolaire pour un examen : jamais les deux.
  final String? periodId;
  final String? semesterId;

  /// La remise d'un devoir ; nulle pour les autres épreuves.
  final RemiseDevoir? delivery;

  /// Sans note, sans publication ni copie, à venir ou du jour.
  final bool editable;
  final DirectionTouch? direction;
  final List<String> programme;
  final String? instructions;
  final List<SujetQuestion> questions;
  final DateTime? subjectPublished;
  final DateTime? answersPublished;
  final DateTime? marksPublished;
  final EvaluationResults? results;
  final String? comparedTo;
  final List<SheetStudent> students;
  final String? previousId;
  final String? nextId;

  const EvaluationSheet({
    required this.line,
    required this.version,
    required this.courseId,
    required this.branch,
    required this.classroom,
    this.teacher,
    this.period,
    this.minutes,
    this.chapters = const [],
    this.chapterIds = const [],
    this.periodId,
    this.semesterId,
    this.delivery,
    this.editable = false,
    this.direction,
    this.programme = const [],
    this.instructions,
    this.questions = const [],
    this.subjectPublished,
    this.answersPublished,
    this.marksPublished,
    this.results,
    this.comparedTo,
    this.students = const [],
    this.previousId,
    this.nextId,
  });

  /// Le serveur avance la version à chaque écriture, pas à chaque note : les
  /// résultats comptent aussi.
  @override
  List<Object?> get props => [
    line,
    version,
    courseId,
    editable,
    direction,
    subjectPublished,
    answersPublished,
    marksPublished,
    results?.average,
    results?.marks,
    students,
    previousId,
    nextId,
  ];
}
