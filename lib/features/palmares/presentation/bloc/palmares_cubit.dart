import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_state.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// Le palmarès d'une classe : le tableau, puis son PDF sur la même question.
class PalmaresCubit extends Cubit<PalmaresState> {
  final ResultatsEditionsRepository _repository;

  PalmaresCubit(this._repository) : super(const PalmaresState());

  Future<void> load(PalmaresQuery query) async {
    emit(
      state.copyWith(
        status: PalmaresStatus.loading,
        query: query,
        clearPalmares: true,
        clearDocumentError: true,
        documentBusy: false,
      ),
    );
    final result = await _repository.palmares(query);
    // Une autre question a pu partir entre-temps : sa réponse seule compte.
    if (isClosed || state.query != query) return;
    result.fold(
      (failure) => emit(_failure(failure)),
      (palmares) => emit(
        state.copyWith(status: PalmaresStatus.ready, palmares: palmares),
      ),
    );
  }

  Future<void> retry() async {
    final query = state.query;
    if (query != null) await load(query);
  }

  void reset() => emit(const PalmaresState());

  /// Le PDF de la question affichée. Chaque appel consomme un numéro de pièce :
  /// un second clic pendant l'attente est ignoré, et rien ne part tant que le
  /// tableau n'est pas sous les yeux (Ctrl+P pendant un chargement, un vide).
  Future<void> requestPdf() async {
    final query = state.query;
    final shown =
        state.status == PalmaresStatus.ready &&
        (state.palmares?.eleves.isNotEmpty ?? false);
    if (query == null || !shown || state.documentBusy) return;
    emit(state.copyWith(documentBusy: true, clearDocumentError: true));
    final result = await _repository.palmaresPdf(query);
    if (isClosed) return;
    // Une autre question, ou plus de classe : ce PDF ne répond plus à rien.
    if (state.query != query || state.status != PalmaresStatus.ready) {
      emit(state.copyWith(documentBusy: false));
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          documentBusy: false,
          documentError: palmaresErrorType(failure),
        ),
      ),
      (document) => emit(
        state.copyWith(
          documentBusy: false,
          document: document,
          documentSerial: state.documentSerial + 1,
        ),
      ),
    );
  }

  PalmaresState _failure(Failure failure) {
    if (failure is ApiValidationFailure &&
        failure.detailCode == 'GRID_NOT_ASSIGNED') {
      return state.copyWith(status: PalmaresStatus.noGrid);
    }
    return state.copyWith(
      status: PalmaresStatus.failure,
      errorType: palmaresErrorType(failure),
      incidentCode: failure is ApiErrorDetails ? failure.incidentId : null,
    );
  }
}

ResultatsErrorType palmaresErrorType(Failure failure) => switch (failure) {
  NetworkFailure() => ResultatsErrorType.network,
  NotFoundFailure() => ResultatsErrorType.notFound,
  ValidationFailure() => ResultatsErrorType.validation,
  UnauthorizedFailure() => ResultatsErrorType.forbidden,
  InvalidCredentialsFailure() => ResultatsErrorType.invalidCredentials,
  TooManyRequestsFailure() => ResultatsErrorType.busy,
  ServerFailure() => ResultatsErrorType.server,
  StorageFailure() => ResultatsErrorType.storage,
  AuthFailure() => ResultatsErrorType.auth,
  _ => ResultatsErrorType.unknown,
};
