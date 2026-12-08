import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

enum SchoolClosingStatus { idle, starting, running, done, failure }

/// Pourquoi une clôture d'école n'a pas démarré ou n'a pas abouti.
enum SchoolClosingFailure {
  /// 422 `CLOSURE_PREVIEW_STALE` : le nombre d'élèves sans note a changé
  /// depuis l'affichage ; la case se réaffiche avec le nouveau nombre.
  previewStale,
  previousOpen,
  notStarted,
  alreadyClosed,
  forbidden,

  /// Le lancement n'a pas eu de réponse : la tâche a pu démarrer. Le bloc
  /// relit la préparation et s'y rattache si elle tourne.
  uncertain,

  /// La tâche elle-même a échoué (redémarrage du serveur…).
  taskFailed,
  refused,
}

class SchoolClosingState extends Equatable {
  final SchoolClosingStatus status;
  final String? cibleKey;
  final String? code;
  final ResultsClosureTask? task;
  final SchoolClosingFailure? failure;
  final String? serverMessage;

  /// Le nouveau compte d'élèves sans note (`previewStale`).
  final int? elevesSansNote;

  /// Le dernier suivi n'a pas eu de réponse : l'écran le dit, et redemande.
  final bool suiviPerdu;

  const SchoolClosingState({
    this.status = SchoolClosingStatus.idle,
    this.cibleKey,
    this.code,
    this.task,
    this.failure,
    this.serverMessage,
    this.elevesSansNote,
    this.suiviPerdu = false,
  });

  bool get busy =>
      status == SchoolClosingStatus.starting ||
      status == SchoolClosingStatus.running;

  @override
  List<Object?> get props => [
    status,
    cibleKey,
    code,
    task,
    failure,
    serverMessage,
    elevesSansNote,
    suiviPerdu,
  ];
}

/// La clôture d'école (§4.2-4.3) : lancée, puis suivie au rythme que le
/// serveur indique (`Retry-After`, doublé jusqu'à 30 s sans réponse). Quitter
/// la page n'arrête rien : au retour, [follow] s'y rattache.
class SchoolClosingCubit extends Cubit<SchoolClosingState> {
  final ResultsDashboardRepository _repository;
  Timer? _timer;
  int _generation = 0;

  SchoolClosingCubit(this._repository) : super(const SchoolClosingState());

  Future<void> launch({
    required String academicYearId,
    required String cibleKey,
    required String code,
    required int elevesSansNoteVus,
    required String gesteId,
  }) async {
    if (state.busy) return;
    _stop();
    emit(
      SchoolClosingState(
        status: SchoolClosingStatus.starting,
        cibleKey: cibleKey,
        code: code,
      ),
    );
    final result = await _repository.close(
      academicYearId: academicYearId,
      cibleKey: cibleKey,
      elevesSansNoteVus: elevesSansNoteVus,
      gesteId: gesteId,
    );
    if (isClosed) return;
    result.fold((failure) {
      final details = failure is ApiErrorDetails ? failure.details : null;
      final count = details?['elevesSansNote'];
      emit(
        SchoolClosingState(
          status: SchoolClosingStatus.failure,
          cibleKey: cibleKey,
          code: code,
          failure: failureOf(failure),
          serverMessage: failure is ApiErrorDetails
              ? failure.serverMessage
              : null,
          elevesSansNote: count is num ? count.toInt() : null,
        ),
      );
    }, (task) => _follow(cibleKey, code, task));
  }

  /// Se rattache à une tâche que le serveur dit en cours (ouverture de la
  /// page, autre poste). Sans effet si elle est déjà suivie.
  void follow(String cibleKey, String? code, String taskId) {
    if (isClosed || state.status == SchoolClosingStatus.starting) return;
    if (state.busy && state.task?.id == taskId) return;
    _stop();
    _follow(
      cibleKey,
      code,
      ResultsClosureTask(id: taskId, statut: ResultsTaskStatut.enCours),
    );
  }

  /// L'issue affichée s'efface (bandeau fermé, modale refermée).
  void dismiss() {
    if (state.busy) return;
    _stop();
    emit(const SchoolClosingState());
  }

  void _follow(String cibleKey, String? code, ResultsClosureTask task) {
    final generation = ++_generation;
    _apply(cibleKey, code, task, generation);
  }

  void _apply(
    String cibleKey,
    String? code,
    ResultsClosureTask task,
    int generation,
  ) {
    if (isClosed || generation != _generation) return;
    switch (task.statut) {
      case ResultsTaskStatut.enCours:
        emit(
          SchoolClosingState(
            status: SchoolClosingStatus.running,
            cibleKey: cibleKey,
            code: code,
            task: task,
          ),
        );
        _schedule(cibleKey, code, task, generation, task.relance);
      case ResultsTaskStatut.terminee:
        emit(
          SchoolClosingState(
            status: SchoolClosingStatus.done,
            cibleKey: cibleKey,
            code: code,
            task: task,
          ),
        );
      case ResultsTaskStatut.echouee:
        emit(
          SchoolClosingState(
            status: SchoolClosingStatus.failure,
            cibleKey: cibleKey,
            code: code,
            task: task,
            failure: SchoolClosingFailure.taskFailed,
            serverMessage: task.erreur?.message,
          ),
        );
    }
  }

  void _schedule(
    String cibleKey,
    String? code,
    ResultsClosureTask task,
    int generation,
    Duration after,
  ) {
    _timer?.cancel();
    _timer = Timer(after, () => _poll(cibleKey, code, task, generation, after));
  }

  Future<void> _poll(
    String cibleKey,
    String? code,
    ResultsClosureTask last,
    int generation,
    Duration previousDelay,
  ) async {
    final result = await _repository.closureTask(last.id);
    if (isClosed || generation != _generation) return;
    result.fold((failure) {
      if (failure is NotFoundFailure || failure is UnauthorizedFailure) {
        emit(
          SchoolClosingState(
            status: SchoolClosingStatus.failure,
            cibleKey: cibleKey,
            code: code,
            task: last,
            failure: failure is UnauthorizedFailure
                ? SchoolClosingFailure.forbidden
                : SchoolClosingFailure.uncertain,
          ),
        );
        return;
      }
      // Réseau perdu : on garde la dernière progression et on redemande, de
      // plus en plus espacé.
      emit(
        SchoolClosingState(
          status: SchoolClosingStatus.running,
          cibleKey: cibleKey,
          code: code,
          task: last,
          suiviPerdu: true,
        ),
      );
      final next = previousDelay * 2;
      _schedule(
        cibleKey,
        code,
        last,
        generation,
        next > AppConstants.bulletinsCloturePollMax
            ? AppConstants.bulletinsCloturePollMax
            : next,
      );
    }, (task) => _apply(cibleKey, code, task, generation));
  }

  void _stop() {
    _generation++;
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }

  static SchoolClosingFailure failureOf(Failure failure) => switch (failure) {
    ApiValidationFailure(detailCode: 'CLOSURE_PREVIEW_STALE') =>
      SchoolClosingFailure.previewStale,
    ApiValidationFailure(detailCode: 'STAGE_PREVIOUS_OPEN') =>
      SchoolClosingFailure.previousOpen,
    ApiValidationFailure(detailCode: 'TARGET_NOT_STARTED') =>
      SchoolClosingFailure.notStarted,
    ApiValidationFailure(detailCode: 'ALREADY_CLOSED') =>
      SchoolClosingFailure.alreadyClosed,
    UnauthorizedFailure() => SchoolClosingFailure.forbidden,
    NetworkFailure() ||
    ServerFailure() ||
    ConflictFailure() => SchoolClosingFailure.uncertain,
    _ => SchoolClosingFailure.refused,
  };
}
