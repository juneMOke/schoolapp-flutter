import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/repositories/class_evaluations_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

part 'class_evaluations_state.dart';

/// Évaluations d'une classe : la classe, un cours, une évaluation. Seul le
/// niveau ouvert se lit ; une réponse qui n'est plus attendue est ignorée.
class ClassEvaluationsCubit extends Cubit<ClassEvaluationsState> {
  final ClassEvaluationsRepository _repository;
  final Future<List<TimetableClassOption>> Function() _classes;
  final ResourceSyncSignals? _source;
  void Function()? _unwatch;
  int _seq = 0;

  ClassEvaluationsCubit({
    required ClassEvaluationsRepository repository,
    required Future<List<TimetableClassOption>> Function() classes,
    ResourceSyncSignals? source,
  }) : _repository = repository,
       _classes = classes,
       _source = source,
       super(const ClassEvaluationsState()) {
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

  void _set(ClassEvaluationsState next) {
    if (!isClosed) emit(next);
  }

  /// À la première connexion, l'écran s'ouvre souvent avant les classes.
  Future<void> _onClassesPulled() async {
    final List<TimetableClassOption> classes;
    try {
      classes = await _classes();
    } catch (_) {
      return;
    }
    if (isClosed || state.classes == null || classes.isEmpty) return;
    _set(state.copyWith(classes: classes));
    if (state.classroom == null) await load();
  }

  /// Relit le niveau ouvert.
  Future<void> load() async {
    final seq = ++_seq;
    if (state.classes == null && !await _readClasses(seq)) return;
    final classroom = state.classroom ?? state.classes!.firstOrNull;
    // Une adresse peut nommer une classe d'une autre année.
    _set(state.copyWith(classroomId: () => classroom?.classroomId));
    if (state.evaluationId case final id?) {
      await _open(
        seq,
        _repository.evaluation(id),
        (level) => state.copyWith(sheetLevel: level),
      );
      await _readYear(seq);
    } else if (state.courseId case final id?) {
      await _open(
        seq,
        _repository.course(id),
        (level) => state.copyWith(courseLevel: level),
      );
    } else if (classroom != null) {
      await _open(
        seq,
        _repository.classroom(classroom.classroomId),
        (level) => state.copyWith(classroomLevel: level),
      );
    }
  }

  Future<bool> _readClasses(int seq) async {
    try {
      var classes = await _classes();
      if (classes.isEmpty && _source != null) {
        await _source.pull();
        classes = await _classes();
      }
      if (seq != _seq) return false;
      _set(state.copyWith(classes: classes));
      return true;
    } catch (_) {
      if (seq == _seq) {
        _set(
          state.copyWith(
            classroomLevel: const Level.failed(StorageFailure()),
            courseLevel: const Level.failed(StorageFailure()),
            sheetLevel: const Level.failed(StorageFailure()),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _open<T>(
    int seq,
    Future<Either<Failure, T>> reading,
    ClassEvaluationsState Function(Level<T> level) place,
  ) async {
    _set(place(Level<T>()));
    final result = await reading;
    if (seq != _seq) return;
    _set(place(result.fold(Level<T>.failed, Level<T>.ready)));
  }

  /// La courbe de l'année sous une évaluation ouverte par un lien. Sans elle,
  /// l'évaluation se lit quand même.
  Future<void> _readYear(int seq) async {
    final sheet = state.sheetLevel.data;
    if (seq != _seq || sheet == null || state.courseOf(sheet) != null) return;
    final result = await _repository.course(sheet.courseId);
    if (seq != _seq) return;
    result.fold(
      (_) {},
      (data) => _set(state.copyWith(courseLevel: Level.ready(data))),
    );
  }

  void selectClass(String classroomId) {
    if (classroomId == state.classroomId) return;
    _set(state.copyWith(classroomId: () => classroomId));
    unawaited(load());
  }

  void showView(ClassView view) => _set(state.copyWith(view: view));

  void showCourseTab(CourseTab tab) => _set(state.copyWith(courseTab: tab));

  void followStudent(String? studentId) =>
      _set(state.copyWith(followedId: () => studentId));

  void showSheetTab(SheetTab tab) => _set(state.copyWith(sheetTab: () => tab));

  void openCourse(String courseId) {
    _set(
      state.copyWith(
        courseId: () => courseId,
        courseTab: CourseTab.evaluations,
        followedId: () => null,
        evaluationId: () => null,
      ),
    );
    unawaited(load());
  }

  /// [courseId] : le cours où ramène le retour.
  void openEvaluation(String evaluationId, {required String courseId}) {
    _set(
      state.copyWith(
        courseId: () => courseId,
        evaluationId: () => evaluationId,
        sheetTab: () => null,
      ),
    );
    unawaited(load());
  }

  /// D'une évaluation à son cours, d'un cours à la classe.
  void back() {
    _set(
      state.evaluationId != null
          ? state.copyWith(evaluationId: () => null, sheetTab: () => null)
          : state.copyWith(
              courseId: () => null,
              courseTab: CourseTab.evaluations,
            ),
    );
    unawaited(load());
  }

  /// L'adresse a changé : lien, rechargement, Précédent.
  void follow({
    required String? classroomId,
    required ClassView view,
    required String? courseId,
    required CourseTab courseTab,
    required String? evaluationId,
    required SheetTab? sheetTab,
  }) {
    final before = state;
    _set(
      state.copyWith(
        classroomId: () =>
            classroomId ?? state.classes?.firstOrNull?.classroomId,
        view: view,
        courseId: () => courseId,
        courseTab: courseTab,
        // Une évaluation s'ouvre dans son cours : le retour en a besoin.
        evaluationId: () => courseId == null ? null : evaluationId,
        sheetTab: () => sheetTab,
      ),
    );
    if (before.classroomId != state.classroomId ||
        before.courseId != state.courseId ||
        before.evaluationId != state.evaluationId) {
      unawaited(load());
    }
  }
}
