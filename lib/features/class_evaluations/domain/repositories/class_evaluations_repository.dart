import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';

/// Évaluations d'une classe, lues en ligne : rien n'est gardé sur l'appareil.
abstract class ClassEvaluationsRepository {
  Future<Either<Failure, ClassEvaluations>> classroom(String classroomId);

  Future<Either<Failure, CourseEvaluations>> course(String courseId);

  Future<Either<Failure, EvaluationSheet>> evaluation(String evaluationId);
}
