import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';

/// Les codes de refus du serveur.
abstract final class CourseRefusal {
  /// Quelqu'un d'autre a modifié le cours entre-temps.
  static const changed = 'COURS_CHANGED';
  static const hours = 'COURS_HOURS_OUT_OF_RANGE';
  static const teacher = 'COURS_TEACHER_UNKNOWN';

  /// Une clôture de bulletins tourne sur la classe.
  static const closing = 'CLASS_CLOSURE_RUNNING';

  static String? of(Failure failure) =>
      failure is ApiErrorDetails ? failure.detailCode : null;
}

/// Les cours d'une classe, lus et modifiés en ligne.
abstract interface class ClassCoursesRepository {
  Future<Either<Failure, ClassCourses>> courses(String classroomId);

  Future<Either<Failure, List<TeacherChoice>>> teachers(String courseId);

  /// L'enseignant et les heures, en un geste ; rend le cours à jour.
  Future<Either<Failure, ClassCourse>> assign(
    ClassCourse course, {
    required String? teacherId,
    required int? hours,
  });

  /// Arrête le cours, ou le reprend ; rend le cours à jour.
  Future<Either<Failure, ClassCourse>> setStopped(
    ClassCourse course, {
    required bool stopped,
  });
}
