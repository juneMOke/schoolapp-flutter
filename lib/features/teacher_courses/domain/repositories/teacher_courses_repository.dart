import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

/// Les cours de l'enseignant, lus et écrits **sur la tablette**.
abstract class TeacherCoursesRepository {
  Future<Either<Failure, TeacherCourses>> load();

  /// Un chapitre et son cours, avancement compris ; échec s'il n'est plus sur
  /// la tablette.
  Future<Either<Failure, OpenChapter>> chapter(
    String courseId,
    String chapterId,
  );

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

  /// Supprime un chapitre de l'enseignant qu'aucune classe n'a commencé.
  Future<Either<Failure, Unit>> deleteChapter(String chapterId);

  /// « Ne pas traiter » une leçon dans [classroomIds], ou, sans [reason], la
  /// remettre.
  Future<Either<Failure, Unit>> markLesson(
    OpenChapter open,
    String lessonId, {
    required Set<String> classroomIds,
    String? reason,
  });

  Future<Either<Failure, Unit>> setGoal(
    OpenChapter open,
    String goalId, {
    required String classroomId,
    required bool reached,
  });

  /// Le contenu entier d'une leçon ; vide, elle n'est plus rédigée.
  Future<Either<Failure, Unit>> saveContent(
    OpenChapter open,
    String lessonId,
    List<LessonBlock> blocks,
  );
}
