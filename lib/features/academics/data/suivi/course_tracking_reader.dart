import 'package:dartz/dartz.dart' hide Evaluation;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_ref_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/suivi/tracked_evaluation_reader.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/cours_notation_detail.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/sous_periode_notation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/teacher/teacher_class.dart';

/// Tous les cours de l'enseignant connecté avec leurs évaluations, lus sur la
/// tablette.
///
/// Les périodes et les moyennes viennent du détail de notation
/// ([CourseRepository.getCoursNotationDetail]) : un seul calcul, celui du
/// serveur, cotes saisies comprises. Ce lecteur y ajoute l'état de chaque
/// évaluation.
class CourseTrackingReader {
  final CourseRepository _courses;
  final TrackedEvaluationReader _evaluations;
  final AcademicsLocalDataSource _academics;
  final AcademicsRefLocalDataSource _ref;
  final CurrentUserContext? _currentUser;

  /// Les classes de l'enseignant, dans l'ordre qui fixe leur couleur.
  final Future<List<TeacherClass>> Function() _classes;

  const CourseTrackingReader({
    required CourseRepository courses,
    required TrackedEvaluationReader evaluations,
    required AcademicsLocalDataSource academics,
    required AcademicsRefLocalDataSource ref,
    required Future<List<TeacherClass>> Function() classes,
    CurrentUserContext? currentUser,
  }) : _courses = courses,
       _evaluations = evaluations,
       _academics = academics,
       _ref = ref,
       _classes = classes,
       _currentUser = currentUser;

  Future<Either<Failure, List<CourseTracking>>> read() async {
    final mine = await _courses.getMyCourses();
    return mine.fold((failure) async => Left(failure), (summaries) async {
      try {
        final classes = await _classes();
        final rank = {for (final (i, c) in classes.indexed) c.id: i};
        final options = {for (final c in classes) c.id: c.option};
        final tracked = <CourseTracking>[];
        for (final summary in summaries) {
          if (summary.classroomUnsynced) continue;
          final classroom = summary.classroom;
          for (final course in summary.courses) {
            final detail = (await _courses.getCoursNotationDetail(
              course.id,
            )).fold((failure) => throw _Unreadable(failure), (d) => d);
            tracked.add(
              CourseTracking(
                coursId: course.id,
                classroomId: classroom.id,
                className: classroom.name,
                room: options[classroom.id]?.room,
                levelCode: options[classroom.id]?.levelCode,
                toneIndex: rank[classroom.id] ?? classes.length,
                branche: course.label,
                students: detail.effectif,
                semesters: await _semesters(detail),
                detail: detail,
              ),
            );
          }
        }
        // Tri stable : à classe égale, l'ordre du barème reste.
        return Right([
          for (var i = 0; i <= classes.length; i++)
            ...tracked.where((c) => c.toneIndex == i),
        ]);
      } on _Unreadable catch (e) {
        return Left(e.failure);
      } catch (e) {
        return Left(StorageFailure(e.toString()));
      }
    });
  }

  Future<List<CourseSemester>> _semesters(CoursNotationDetail detail) async {
    final evaluations = await _evaluations.ofCourse(
      await _academics.getEvaluationsForCours(detail.coursId),
      classroomId: detail.classroomId,
      stopped: detail.arreteLe != null,
    );
    final dates = {
      for (final sp in await _ref.getSousPeriodesForPeriodes([
        for (final p in detail.periodes) p.periodeScolaireId,
      ], ownerUid: _currentUser?.uid))
        sp.id: (_day(sp.startDate), _day(sp.endDate)),
    };
    final semesters = [...detail.periodes]
      ..sort((a, b) => a.ordre.compareTo(b.ordre));
    var rank = 0;
    return [
      for (final p in semesters)
        CourseSemester(
          id: p.periodeScolaireId,
          ordre: p.ordre,
          closed: p.statut == StatutPeriode.cloturee,
          periods: [
            for (final sp in p.sousPeriodes)
              _period(p, sp, ++rank, dates[sp.sousPeriodeId], evaluations),
            ?_exam(p, evaluations),
          ],
        ),
    ];
  }

  static CoursePeriod _period(
    PeriodeNotation parent,
    SousPeriodeNotation sp,
    int rank,
    (DateTime?, DateTime?)? dates,
    List<TrackedEvaluation> evaluations,
  ) => CoursePeriod(
    id: sp.sousPeriodeId,
    isExam: false,
    ordre: rank,
    intitule: sp.intitule,
    closed:
        sp.statut == StatutPeriode.cloturee ||
        parent.statut == StatutPeriode.cloturee,
    start: dates?.$1,
    end: dates?.$2,
    average: sp.moyenneClasse,
    gradedStudents: sp.nombreElevesNotes,
    above50: sp.nombreEleves50,
    students: sp.moyennesEleves,
    evaluations: [
      for (final e in evaluations)
        if (e.sousPeriodeId == sp.sousPeriodeId) e,
    ],
  );

  /// Nul quand le cours n'a pas d'examen sur cette période et qu'aucun n'y a
  /// été créé.
  static CoursePeriod? _exam(
    PeriodeNotation p,
    List<TrackedEvaluation> evaluations,
  ) {
    final exams = [
      for (final e in evaluations)
        if (e.periodeScolaireId == p.periodeScolaireId) e,
    ];
    if (!p.intituleExamen.exists && exams.isEmpty) return null;
    return CoursePeriod(
      id: p.periodeScolaireId,
      isExam: true,
      ordre: p.ordre,
      intitule: p.intituleExamen.intitule,
      closed: p.statut == StatutPeriode.cloturee,
      average: p.examen?.moyenneGenerale,
      evaluations: exams,
    );
  }

  static DateTime? _day(String? iso) {
    final parsed = iso == null ? null : DateTime.tryParse(iso);
    return parsed == null
        ? null
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
  }
}

class _Unreadable implements Exception {
  final Failure failure;
  const _Unreadable(this.failure);
}
