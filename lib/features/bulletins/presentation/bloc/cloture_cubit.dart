import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';

enum ClotureStatus {
  idle,

  /// Le lancement est parti, la tâche n'est pas encore connue.
  starting,

  /// La tâche tourne sur le serveur ; l'écran la suit.
  running,
  done,
  failure,
}

/// Pourquoi une clôture n'a pas abouti — chaque cas a sa phrase.
enum ClotureFailure {
  /// 422 `STAGE_PREVIOUS_OPEN` : l'étape (ou la période) d'avant n'a aucune
  /// pièce.
  previousOpen,

  /// Le serveur a redémarré pendant la tâche (`CLOTURE_INTERRUPTED`) : les
  /// bulletins scellés sont acquis, la reprise scelle les manquants.
  interrupted,

  /// La tâche n'avançait plus (`CLOTURE_STALLED`) : relancer la remplace et
  /// reprend les élèves manquants.
  stalled,

  /// Le serveur génère déjà trop de clôtures (`CLOTURE_REJECTED`) : rien n'a
  /// commencé, réessayer dans quelques minutes.
  busy,

  /// Le lancement n'a pas eu de réponse (coupure, 5xx) : la tâche a pu
  /// démarrer. L'écran relit l'état et s'y rattache si elle tourne.
  uncertain,
  forbidden,

  /// 422 `EXAM_REQUIRED` : personne n'a l'examen de certains cours.
  examRequired,

  /// Un autre refus ou un autre échec de la tâche : la phrase du serveur
  /// s'affiche telle quelle.
  refused,
}

class ClotureState extends Equatable {
  final ClotureStatus status;
  final BulletinCible? cible;
  final ClotureTask? task;
  final ClotureFailure? failure;
  final String? serverMessage;

  /// Le dernier suivi n'a pas eu de réponse : l'écran le dit, et redemande.
  final bool suiviPerdu;

  /// Les cours sans examen saisi, quand le serveur a refusé pour eux.
  final List<BulletinExamenManquant> examens;

  const ClotureState({
    this.status = ClotureStatus.idle,
    this.cible,
    this.task,
    this.failure,
    this.serverMessage,
    this.suiviPerdu = false,
    this.examens = const [],
  });

  bool get busy =>
      status == ClotureStatus.starting || status == ClotureStatus.running;

  @override
  List<Object?> get props => [
    status,
    cible,
    task,
    failure,
    serverMessage,
    suiviPerdu,
    examens,
  ];
}

/// La clôture d'une étape ou d'une période. Elle tourne sur le serveur
/// (contrat du 2026-12-08, D3) : l'écran la lance, puis suit sa progression
/// au rythme que le serveur indique (`Retry-After`), tant qu'il est ouvert.
/// Quitter l'écran n'arrête rien : au retour, [suivre] s'y rattache.
class ClotureCubit extends Cubit<ClotureState> {
  final BulletinsRepository _repository;
  Timer? _timer;

  /// Change à chaque nouvelle tâche suivie : un suivi d'une tâche précédente
  /// qui répond en retard ne la remplace pas.
  int _generation = 0;

  ClotureCubit(this._repository) : super(const ClotureState());

  Future<void> cloturer(BulletinCible cible) async {
    if (state.busy) return;
    _stop();
    final generation = _generation;
    emit(ClotureState(status: ClotureStatus.starting, cible: cible));
    final result = await _repository.cloturer(cible);
    // La classe a été quittée pendant le lancement : sa clôture ne s'affiche
    // pas sous une autre. Au retour, l'état relu s'y rattache.
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) => emit(
        ClotureState(
          status: ClotureStatus.failure,
          cible: cible,
          failure: _kind(failure),
          serverMessage: failure is ApiErrorDetails
              ? failure.serverMessage
              : null,
          examens: failure is ApiValidationFailure
              ? BulletinExamenManquant.of(failure.details)
              : const [],
        ),
      ),
      (task) => _follow(cible, task),
    );
  }

  /// Déclare un cours « sans examen » ; rend l'échec, s'il y en a un. Le
  /// refus disparaît avec le dernier cours déclaré : il reste à sceller.
  Future<Failure?> declarerSansExamen(
    BulletinExamenManquant examen, {
    String motif = '',
  }) async {
    final result = await _repository.declarerSansExamen(examen, motif: motif);
    return result.fold((failure) => failure, (_) {
      if (isClosed || state.failure != ClotureFailure.examRequired) return null;
      final reste = [
        for (final e in state.examens)
          if (e != examen) e,
      ];
      emit(
        reste.isEmpty
            ? const ClotureState()
            : ClotureState(
                status: state.status,
                cible: state.cible,
                failure: state.failure,
                serverMessage: state.serverMessage,
                examens: reste,
              ),
      );
      return null;
    });
  }

  /// Se rattache à une clôture que le serveur dit en cours (ouverture de
  /// l'écran, autre poste). Sans effet si elle est déjà suivie.
  void suivre(BulletinCible cible, ClotureEnCours enCours) {
    if (isClosed) return;
    if (state.busy && state.task?.id == enCours.clotureId) return;
    if (state.status == ClotureStatus.starting) return;
    _stop();
    _follow(
      cible,
      ClotureTask(
        id: enCours.clotureId,
        statut: ClotureTaskStatut.enCours,
        total: enCours.total,
        emis: enCours.emis,
      ),
    );
  }

  /// Le bandeau disparaît quand on change de classe. Une tâche lancée ou en
  /// cours n'est plus suivie, mais continue sur le serveur.
  void dismiss() {
    _stop();
    emit(const ClotureState());
  }

  void _follow(BulletinCible cible, ClotureTask task) {
    final generation = ++_generation;
    _apply(cible, task, generation);
  }

  void _apply(BulletinCible cible, ClotureTask task, int generation) {
    if (isClosed || generation != _generation) return;
    switch (task.statut) {
      case ClotureTaskStatut.enCours:
        emit(
          ClotureState(status: ClotureStatus.running, cible: cible, task: task),
        );
        _schedule(cible, task, generation, task.relance);
      case ClotureTaskStatut.terminee:
        emit(
          ClotureState(status: ClotureStatus.done, cible: cible, task: task),
        );
      case ClotureTaskStatut.echouee:
        emit(
          ClotureState(
            status: ClotureStatus.failure,
            cible: cible,
            task: task,
            failure: _taskFailure(task.erreurCode),
            serverMessage: task.erreurMessage,
          ),
        );
    }
  }

  void _schedule(
    BulletinCible cible,
    ClotureTask task,
    int generation,
    Duration after,
  ) {
    _timer?.cancel();
    _timer = Timer(after, () => _poll(cible, task, generation, after));
  }

  Future<void> _poll(
    BulletinCible cible,
    ClotureTask last,
    int generation,
    Duration previousDelay,
  ) async {
    final result = await _repository.cloture(last.id);
    if (isClosed || generation != _generation) return;
    result.fold((failure) {
      if (failure is NotFoundFailure || failure is UnauthorizedFailure) {
        emit(
          ClotureState(
            status: ClotureStatus.failure,
            cible: cible,
            task: last,
            failure: failure is UnauthorizedFailure
                ? ClotureFailure.forbidden
                : ClotureFailure.uncertain,
          ),
        );
        return;
      }
      // Réseau perdu : on garde la dernière progression et on redemande, de
      // plus en plus espacé.
      emit(
        ClotureState(
          status: ClotureStatus.running,
          cible: cible,
          task: last,
          suiviPerdu: true,
        ),
      );
      final next = previousDelay * 2;
      _schedule(
        cible,
        last,
        generation,
        next > AppConstants.bulletinsCloturePollMax
            ? AppConstants.bulletinsCloturePollMax
            : next,
      );
    }, (task) => _apply(cible, task, generation));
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

  /// `CLOTURE_FAILED` ou un code métier (la classe a changé depuis le
  /// lancement) : la phrase du serveur s'affiche telle quelle.
  static ClotureFailure _taskFailure(String? code) => switch (code) {
    ClotureTask.interruptedCode => ClotureFailure.interrupted,
    ClotureTask.stalledCode => ClotureFailure.stalled,
    ClotureTask.rejectedCode => ClotureFailure.busy,
    _ => ClotureFailure.refused,
  };

  static ClotureFailure _kind(Failure failure) => switch (failure) {
    ApiValidationFailure(detailCode: 'STAGE_PREVIOUS_OPEN') =>
      ClotureFailure.previousOpen,
    ApiValidationFailure(detailCode: 'EXAM_REQUIRED') =>
      ClotureFailure.examRequired,
    // Un 409 ne sort plus (une tâche par cible) ; s'il sortait, une clôture
    // tourne : l'écran relit l'état et s'y rattache.
    ConflictFailure() ||
    NetworkFailure() ||
    ServerFailure() => ClotureFailure.uncertain,
    UnauthorizedFailure() => ClotureFailure.forbidden,
    _ => ClotureFailure.refused,
  };
}
