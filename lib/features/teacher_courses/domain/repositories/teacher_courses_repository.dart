import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

/// Les cours de l'enseignant, lus et écrits **sur la tablette**.
abstract class TeacherCoursesRepository {
  Future<Either<Failure, TeacherCourses>> load();

  /// Ajoute un chapitre pour toutes les classes du cours qui suivent sa
  /// branche, ou renvoie un chapitre refusé.
  Future<Either<Failure, SavedChapter>> saveChapter(
    TeacherCourse course,
    TeacherChapterDraft draft,
  );

  /// Ce qui a été saisi pour un chapitre refusé, à corriger.
  Future<Either<Failure, TeacherChapterDraft>> draftOf(
    TeacherCourse course,
    String chapterId,
  );

  /// Retire un chapitre que le serveur a refusé et n'a jamais eu.
  Future<Either<Failure, Unit>> discardChapter(String chapterId);
}
