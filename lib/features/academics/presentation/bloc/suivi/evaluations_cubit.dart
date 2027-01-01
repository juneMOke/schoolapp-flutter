import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_failure.dart';
import 'package:school_app_flutter/core/offline/pull_run_report.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';

export 'evaluations_state.dart';

/// Cours ▸ Mes évaluations : les cours de l'enseignant et leurs évaluations,
/// lus sur la tablette et relus à chaque descente ou geste.
class EvaluationsCubit extends Cubit<EvaluationsState> {
  final Future<Either<Failure, List<CourseTracking>>> Function() _read;
  final Future<PullRunReport?> Function() _pull;
  final DateTime Function() _schoolToday;

  /// Le flux dont la panne explique une liste vide.
  final String _mainResource;
  StreamSubscription<Set<String>>? _pulls;

  /// Seule la dernière lecture demandée s'affiche.
  int _seq = 0;

  EvaluationsCubit({
    required Future<Either<Failure, List<CourseTracking>>> Function() read,
    required Future<PullRunReport?> Function() pull,
    required DateTime Function() schoolToday,
    required String mainResource,
    Stream<Set<String>>? pulls,
    Set<String> watched = const {},
  }) : _read = read,
       _pull = pull,
       _schoolToday = schoolToday,
       _mainResource = mainResource,
       super(EvaluationsState(today: schoolToday())) {
    _pulls = pulls?.listen((resources) {
      if (resources.intersection(watched).isNotEmpty) unawaited(refresh());
    }, onError: (_) {});
  }

  /// Le local d'abord ; vide, il ne veut rien dire avant la fin du tirage.
  Future<void> load() async {
    if (state.status == EvaluationsStatus.failure) {
      emit(state.copyWith(status: EvaluationsStatus.loading, failure: null));
    }
    await _show(settled: false);
    PullRunReport? report;
    try {
      report = await _pull();
    } catch (_) {}
    if (isClosed) return;
    await _show(failure: pullFailure(report, resource: _mainResource));
  }

  /// Relit la tablette : après un geste, une descente, un changement de jour.
  Future<void> refresh() =>
      _show(settled: state.status == EvaluationsStatus.ready);

  Future<void> _show({bool settled = true, Failure? failure}) async {
    final seq = ++_seq;
    final result = await _read();
    if (isClosed || seq != _seq) return;
    result.fold(
      (error) {
        if (!settled || state.status == EvaluationsStatus.ready) return;
        emit(state.copyWith(status: EvaluationsStatus.failure, failure: error));
      },
      (courses) {
        if (courses.isEmpty && !settled) return;
        if (courses.isEmpty && failure != null) {
          emit(
            state.copyWith(status: EvaluationsStatus.failure, failure: failure),
          );
          return;
        }
        emit(
          state.copyWith(
            status: EvaluationsStatus.ready,
            failure: null,
            today: _schoolToday(),
            courses: courses,
          ),
        );
      },
    );
  }

  void showList(EvaluationsList list) => emit(state.copyWith(list: list));

  /// Ouvre un cours ; sans [periodId], sur sa période en cours.
  void openCourse(String courseId, {String? periodId, bool exam = false}) =>
      emit(
        state.copyWith(
          courseId: courseId,
          periodId: periodId,
          periodIsExam: periodId != null && exam,
        ),
      );

  void closeCourse() =>
      emit(state.copyWith(courseId: null, periodId: null, periodIsExam: false));

  void showPeriod(CoursePeriod period) =>
      emit(state.copyWith(periodId: period.id, periodIsExam: period.isExam));

  void openEvaluation(String id) =>
      emit(state.copyWith(evaluationId: id, step: null));

  void showStep(EvaluationStep step) => emit(state.copyWith(step: step));

  /// Revient au cours ou à la liste d'où l'on vient, relus.
  void closeEvaluation() {
    emit(state.copyWith(evaluationId: null, step: null));
    unawaited(refresh());
  }

  /// Ce que dit l'adresse, d'un bloc : une seule émission.
  void follow({
    required EvaluationsList list,
    String? courseId,
    String? periodId,
    bool exam = false,
    String? evaluationId,
    EvaluationStep? step,
  }) => emit(
    state.copyWith(
      list: list,
      courseId: courseId,
      periodId: periodId,
      periodIsExam: exam,
      evaluationId: evaluationId,
      step: step,
    ),
  );

  @override
  Future<void> close() async {
    await _pulls?.cancel();
    return super.close();
  }
}
