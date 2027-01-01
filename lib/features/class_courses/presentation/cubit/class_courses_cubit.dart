import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

part 'class_courses_state.dart';

/// Cours d'une classe : une classe à la fois, lue en ligne. Seule la dernière
/// demandée s'affiche.
class ClassCoursesCubit extends Cubit<ClassCoursesState> {
  final ClassCoursesRepository _repository;
  final Future<List<TimetableClassOption>> Function() _classes;
  final ResourceSyncSignals? _source;
  void Function()? _unwatch;
  int _seq = 0;

  ClassCoursesCubit({
    required ClassCoursesRepository repository,
    required Future<List<TimetableClassOption>> Function() classes,
    ResourceSyncSignals? source,
  }) : _repository = repository,
       _classes = classes,
       _source = source,
       super(const ClassCoursesState()) {
    _unwatch = source?.watch(
      () => unawaited(_onClassesPulled()),
      onFlush: false,
    );
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }

  /// Les classes viennent de descendre : à la première connexion, l'écran
  /// s'ouvre souvent avant elles.
  Future<void> _onClassesPulled() async {
    final List<TimetableClassOption> classes;
    try {
      classes = await _classes();
    } catch (_) {
      return;
    }
    // Avant la première lecture, c'est elle qui les prendra.
    if (isClosed || state.classes == null || classes.isEmpty) return;
    _set(state.copyWith(classes: classes));
    if (state.classroom == null) await load();
  }

  void _set(ClassCoursesState next) {
    if (!isClosed) emit(next);
  }

  /// Relit tout ; [quiet] garde la liste à l'écran pendant la lecture.
  Future<void> load({bool quiet = false}) async {
    final seq = ++_seq;
    if (!quiet) {
      _set(state.copyWith(load: CoursesLoad.loading, failure: () => null));
    }
    if (state.classes == null) {
      try {
        var classes = await _classes();
        if (classes.isEmpty && _source != null) {
          await _source.pull();
          classes = await _classes();
        }
        if (seq != _seq) return;
        _set(state.copyWith(classes: classes));
      } catch (_) {
        if (seq != _seq) return;
        _set(
          state.copyWith(
            load: CoursesLoad.failure,
            failure: () => const StorageFailure(),
          ),
        );
        return;
      }
    }
    // Une adresse peut nommer une classe d'une autre année.
    final classroom = state.classroom ?? state.classes!.firstOrNull;
    if (classroom == null) {
      _set(state.copyWith(load: CoursesLoad.ready, data: () => null));
      return;
    }
    final id = classroom.classroomId;
    _set(state.copyWith(classroomId: () => id));
    final result = await _repository.courses(id);
    if (seq != _seq) return;
    result.fold(
      (failure) {
        if (quiet && state.load == CoursesLoad.ready) return;
        _set(state.copyWith(load: CoursesLoad.failure, failure: () => failure));
      },
      (data) => _set(
        state.copyWith(
          load: CoursesLoad.ready,
          data: () => data,
          failure: () => null,
          courseId: () => data.course(state.courseId)?.id,
        ),
      ),
    );
  }

  void selectClass(String classroomId) {
    if (classroomId == state.classroomId) return;
    _set(
      state.copyWith(
        classroomId: () => classroomId,
        data: () => null,
        courseId: () => null,
        savedId: () => null,
      ),
    );
    unawaited(load());
  }

  void show(CoursesView view) =>
      _set(state.copyWith(view: view, savedId: () => null));

  void openCourse(String? courseId) =>
      _set(state.copyWith(courseId: () => courseId));

  /// L'adresse a changé : lien, rechargement, Précédent.
  void follow({
    required String? classroomId,
    required CoursesView view,
    required String? courseId,
  }) {
    final next = classroomId ?? state.classes?.firstOrNull?.classroomId;
    final moved = next != null && next != state.classroomId;
    _set(
      state.copyWith(
        view: view,
        courseId: () => courseId,
        classroomId: moved ? () => next : null,
        data: moved ? () => null : null,
      ),
    );
    if (moved) unawaited(load());
  }

  Future<Either<Failure, List<TeacherChoice>>> teachers(String courseId) =>
      _repository.teachers(courseId);

  Future<Either<Failure, ClassCourse>> assign(
    ClassCourse course, {
    required String? teacherId,
    required int? hours,
  }) => _write(_repository.assign(course, teacherId: teacherId, hours: hours));

  Future<Either<Failure, ClassCourse>> setStopped(
    ClassCourse course, {
    required bool stopped,
  }) => _write(_repository.setStopped(course, stopped: stopped));

  /// Un geste sur un cours. Il change aussi la charge affichée sur les autres
  /// : la classe se relit derrière.
  Future<Either<Failure, ClassCourse>> _write(
    Future<Either<Failure, ClassCourse>> gesture,
  ) async {
    final classroomId = state.classroomId;
    final result = await gesture;
    if (classroomId != state.classroomId) return result;
    final saved = result.toOption().toNullable();
    if (saved != null) {
      _set(state.copyWith(data: () => state.data?.replacing(saved)));
      unawaited(load(quiet: true));
    } else if (result.fold(CourseRefusal.of, (_) => null) ==
        CourseRefusal.changed) {
      // La fenêtre repart des valeurs à jour.
      await load(quiet: true);
    }
    return result;
  }

  /// La fenêtre est refermée : la ligne enregistrée s'allume.
  void highlight(String courseId) =>
      _set(state.copyWith(savedId: () => courseId));
}
