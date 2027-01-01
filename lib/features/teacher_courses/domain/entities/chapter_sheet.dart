import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_note.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_ressource.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

/// Un objectif de la préparation et les classes qui l'ont atteint.
class ChapterGoal extends Equatable {
  final String id;
  final String text;
  final Set<String> reachedIn;

  const ChapterGoal({
    required this.id,
    required this.text,
    this.reachedIn = const {},
  });

  @override
  List<Object?> get props => [id, text, reachedIn];
}

/// Une évaluation qui porte sur le chapitre, dans une classe.
class ChapterEvaluation extends Equatable {
  final String id;
  final String coursId;
  final String classroomId;
  final TypeEvaluation type;
  final String? title;
  final DateTime date;

  const ChapterEvaluation({
    required this.id,
    required this.coursId,
    required this.classroomId,
    required this.type,
    required this.date,
    this.title,
  });

  @override
  List<Object?> get props => [id, coursId, classroomId, type, title, date];
}

/// Ce que l'enseignant prépare pour un chapitre commun, et ce que ses classes
/// en font. Le chapitre et l'avancement viennent, eux, du cours.
class ChapterSheet extends Equatable {
  final List<ChapterGoal> goals;
  final List<String> strategies;

  /// La plus récente en tête.
  final List<ChapitreNote> notes;
  final List<ChapitreRessource> resources;

  /// Par leçon ; absente, pas encore rédigée.
  final Map<String, List<LessonBlock>> contents;
  final List<ChapterEvaluation> evaluations;

  /// Le serveur a refusé un changement fait ici.
  final bool refused;

  const ChapterSheet({
    this.goals = const [],
    this.strategies = const [],
    this.notes = const [],
    this.resources = const [],
    this.contents = const {},
    this.evaluations = const [],
    this.refused = false,
  });

  List<LessonBlock> contentOf(String lessonId) =>
      contents[lessonId] ?? const [];

  @override
  List<Object?> get props => [
    goals,
    strategies,
    notes,
    resources,
    contents,
    evaluations,
    refused,
  ];
}

/// Un chapitre ouvert : son cours, et ce que l'enseignant y prépare.
class OpenChapter extends Equatable {
  final TeacherCourse course;
  final ProgrammeChapter chapter;
  final ChapterSheet sheet;

  const OpenChapter({
    required this.course,
    required this.chapter,
    this.sheet = const ChapterSheet(),
  });

  /// L'enseignant l'a ajouté : il le modifie en entier.
  bool get mine => course.mine.contains(chapter.id);

  /// Le serveur ne retire ni un chapitre commencé, ni un chapitre évalué.
  bool get deletable => mine && !chapter.started && sheet.evaluations.isEmpty;

  @override
  List<Object?> get props => [course, chapter, sheet];
}
