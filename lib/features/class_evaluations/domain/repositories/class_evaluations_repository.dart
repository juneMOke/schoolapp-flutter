import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';

/// Évaluations d'une classe, lues et écrites en ligne : rien n'est
/// gardé sur l'appareil.
abstract class ClassEvaluationsRepository {
  Future<Either<Failure, ClassEvaluations>> classroom(String classroomId);

  Future<Either<Failure, CourseEvaluations>> course(String courseId);

  Future<Either<Failure, EvaluationSheet>> evaluation(String evaluationId);

  /// [semesters] : combien l'année en compte, pour nommer un examen.
  Future<Either<Failure, EvaluationPreparation>> preparation(
    String courseId, {
    required int semesters,
  });

  /// Toutes ou aucune ; rend les évaluations dans le même ordre.
  Future<Either<Failure, List<EvaluationSheet>>> create(
    List<NewEvaluation> evaluations,
  );

  Future<Either<Failure, EvaluationSheet>> save(
    EvaluationSheet sheet,
    EvaluationChange change,
  );

  Future<Either<Failure, EvaluationSheet>> announce(
    EvaluationSheet sheet, {
    required bool announced,
  });
}
