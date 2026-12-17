import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';

/// Lit le dossier d'un élève (lecture 100 % locale) et le relit à chaque
/// changement qui le touche (R1, A2 : un manque comblé disparaît aussitôt).
///
/// Un dossier déjà affiché ne repasse jamais par les fantômes : une relecture
/// remplace la vue en place ; un échec de relecture garde la dernière vue.
class DossierCubit extends Cubit<DossierState> {
  final DossierRepository _repository;

  /// Délai avant les fantômes (Q4 : « au-delà de 150 ms »).
  final Duration skeletonDelay;

  /// Les changements arrivent en rafales (cinq sources fusionnées) : une
  /// seule relecture par rafale.
  final Duration changesDebounce;

  StreamSubscription<void>? _changes;
  Timer? _skeletonTimer;
  Timer? _debounce;
  String? _enrollmentId;
  int _generation = 0;

  DossierCubit(
    this._repository, {
    this.skeletonDelay = AppMotion.fast,
    this.changesDebounce = AppMotion.fast,
  }) : super(const DossierState());

  /// Le dépôt lu : la modification enregistre par le même.
  DossierRepository get repository => _repository;

  /// Ouvre le dossier [enrollmentId] et s'abonne à ses changements.
  Future<void> open(String enrollmentId) async {
    _enrollmentId = enrollmentId;
    await _changes?.cancel();
    _changes = _repository.changes(enrollmentId).listen((_) {
      _debounce?.cancel();
      _debounce = Timer(changesDebounce, () => unawaited(_load(silent: true)));
    });
    await _load(silent: false);
  }

  /// « Réessayer » : après une erreur d'ouverture, ou les frais (R10).
  Future<void> reload() => _load(silent: state.view != null);

  Future<void> _load({required bool silent}) async {
    final id = _enrollmentId;
    if (id == null || isClosed) return;
    final generation = ++_generation;
    if (!silent) {
      emit(const DossierState());
      _skeletonTimer?.cancel();
      _skeletonTimer = Timer(skeletonDelay, () {
        if (!isClosed && state.phase == DossierPhase.loading) {
          emit(state.copyWith(skeleton: true));
        }
      });
    }
    final result = await _repository.load(id);
    // Une relecture plus récente l'emporte ; un cubit fermé n'émet plus.
    if (isClosed || generation != _generation) return;
    _skeletonTimer?.cancel();
    result.fold(
      (failure) => emit(
        state.view != null
            ? state.copyWith(phase: DossierPhase.loaded)
            : DossierState(phase: DossierPhase.error, failure: failure),
      ),
      (view) => emit(DossierState(phase: DossierPhase.loaded, view: view)),
    );
  }

  @override
  Future<void> close() async {
    _skeletonTimer?.cancel();
    _debounce?.cancel();
    await _changes?.cancel();
    return super.close();
  }
}
