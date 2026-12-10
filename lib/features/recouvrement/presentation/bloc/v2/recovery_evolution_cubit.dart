import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_dashboard_repository.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_dashboard_cubit.dart';

class RecoveryEvolutionState extends Equatable {
  final RecoveryLoadStatus status;
  final RecoveryEvolution? evolution;
  final Failure? failure;

  const RecoveryEvolutionState({
    this.status = RecoveryLoadStatus.initial,
    this.evolution,
    this.failure,
  });

  @override
  List<Object?> get props => [status, evolution, failure];
}

/// La courbe du taux (Recouvrement v3, § 4.3), en ligne seulement. Seuls les
/// frais et le périmètre la changent : la règle n'y entre pas.
class RecoveryEvolutionCubit extends Cubit<RecoveryEvolutionState> {
  final RecoveryDashboardRepository _repository;
  var _generation = 0;
  ({String year, List<String> fees, String scope, String? scopeId})? _asked;

  RecoveryEvolutionCubit(this._repository)
    : super(const RecoveryEvolutionState());

  /// Ne relit pas une courbe déjà demandée pour les mêmes frais et le même
  /// périmètre, sauf [force] (« Actualiser », « Réessayer »).
  Future<void> load(
    String academicYearId,
    RecoveryQuestion question, {
    bool force = false,
  }) async {
    final key = (
      year: academicYearId,
      fees: question.feeCodes,
      scope: question.scope.wire,
      scopeId: question.scopeId,
    );
    final same =
        _asked != null &&
        _asked!.year == key.year &&
        _asked!.scope == key.scope &&
        _asked!.scopeId == key.scopeId &&
        listEquals(_asked!.fees, key.fees);
    if (same && !force && state.status != RecoveryLoadStatus.failure) return;
    _asked = key;
    final generation = ++_generation;
    emit(
      RecoveryEvolutionState(
        status: RecoveryLoadStatus.loading,
        evolution: same ? state.evolution : null,
      ),
    );
    final result = await _repository.evolution(academicYearId, question);
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) => emit(
        RecoveryEvolutionState(
          status: RecoveryLoadStatus.failure,
          failure: failure,
        ),
      ),
      (evolution) => emit(
        RecoveryEvolutionState(
          status: RecoveryLoadStatus.success,
          evolution: evolution,
        ),
      ),
    );
  }

  /// Après un échec : la même demande.
  Future<void> retry(String academicYearId, RecoveryQuestion question) =>
      load(academicYearId, question, force: true);
}
