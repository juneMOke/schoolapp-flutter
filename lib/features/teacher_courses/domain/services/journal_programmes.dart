import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_chapter_refs.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_prefill.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

/// Les programmes de « Mes cours » tels que le journal les cite : par cours,
/// ses chapitres de classe numérotés comme à l'écran, leurs leçons, et le
/// chapitre où en est la classe.
abstract final class JournalProgrammes {
  static Map<String, JournalProgramme> of(TeacherCourses data) => {
    for (final course in data.courses)
      if (course.programme.chapters.isNotEmpty)
        for (final c in course.courses) c.coursId: _of(course, c),
  };

  static JournalProgramme _of(TeacherCourse course, ClassCourse cours) {
    final chapters = <String, JournalChapterRef>{};
    JournalChapterRef? planned;
    for (final (i, chapter) in course.programme.chapters.indexed) {
      final id = course.classChapters[chapter.id]?[cours.coursId];
      if (id == null) continue;
      final ref = JournalChapterRef(
        id: id,
        number: i + 1,
        title: chapter.title,
        lessons: [
          for (final l in chapter.lessons)
            JournalLessonRef(
              id: l.id,
              title: JournalPrefill.plain(l.title),
              goal: l.goal,
              settled: switch (l.of(cours.classroomId).progress) {
                LessonProgress.done || LessonProgress.untreated => true,
                LessonProgress.ongoing || LessonProgress.coming => false,
              },
            ),
        ],
      );
      chapters[id] = ref;
      if (chapter.of(cours.classroomId) != ChapterProgress.done) {
        planned ??= ref;
      }
    }
    return (chapters: chapters, planned: planned);
  }
}
