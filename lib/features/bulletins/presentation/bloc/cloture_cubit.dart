import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';

enum ClotureStatus { idle, running, done, failure }

/// Pourquoi une clôture n'a pas abouti — chaque cas a sa phrase.
enum ClotureFailure {
  /// 422 `STAGE_PREVIOUS_OPEN` : l'étape d'avant n'a aucune pièce.
  previousOpen,

  /// 409 : une clôture de la classe est déjà en cours.
  inProgress,

  /// Coupure, délai dépassé, 5xx : la clôture a pu aboutir en partie. L'écran
  /// relit l'état ; une étape coupée revient « incomplète » et se reprend.
  uncertain,
  forbidden,

  /// Un autre refus du serveur : sa phrase s'affiche telle quelle.
  refused,
}

class ClotureState extends Equatable {
  final ClotureStatus status;
  final BulletinCible? cible;
  final ClotureResult? result;
  final ClotureFailure? failure;
  final String? serverMessage;

  const ClotureState({
    this.status = ClotureStatus.idle,
    this.cible,
    this.result,
    this.failure,
    this.serverMessage,
  });

  @override
  List<Object?> get props => [status, cible, result, failure, serverMessage];
}

/// La clôture d'une étape ou d'une période : un appel, long et irréversible.
/// Un seul à la fois ; l'écran relit l'état quelle que soit l'issue.
class ClotureCubit extends Cubit<ClotureState> {
  final BulletinsRepository _repository;

  ClotureCubit(this._repository) : super(const ClotureState());

  Future<void> cloturer(BulletinCible cible) async {
    if (state.status == ClotureStatus.running) return;
    emit(ClotureState(status: ClotureStatus.running, cible: cible));
    final result = await _repository.cloturer(cible);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ClotureState(
          status: ClotureStatus.failure,
          cible: cible,
          failure: _kind(failure),
          serverMessage: failure is ApiErrorDetails
              ? failure.serverMessage
              : null,
        ),
        (result) => ClotureState(
          status: ClotureStatus.done,
          cible: cible,
          result: result,
        ),
      ),
    );
  }

  /// Le bandeau d'issue disparaît quand on change de classe.
  void dismiss() {
    if (state.status == ClotureStatus.running) return;
    emit(const ClotureState());
  }

  static ClotureFailure _kind(Failure failure) => switch (failure) {
    ApiValidationFailure(detailCode: 'STAGE_PREVIOUS_OPEN') =>
      ClotureFailure.previousOpen,
    ConflictFailure() => ClotureFailure.inProgress,
    NetworkFailure() || ServerFailure() => ClotureFailure.uncertain,
    UnauthorizedFailure() => ClotureFailure.forbidden,
    _ => ClotureFailure.refused,
  };
}
