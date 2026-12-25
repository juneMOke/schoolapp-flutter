import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

enum ResultsClosureStatus { initial, loading, success, failure }

enum ResultsReopenStatus { idle, sending, done, failure }

/// Pourquoi une réouverture n'a pas abouti — chaque cas a sa phrase.
enum ResultsReopenFailure {
  notLast,
  published,
  motifRequired,
  forbidden,
  network,
  refused,
}

class ResultsClosureState extends Equatable {
  final ResultsClosureStatus status;
  final ResultsClosureBoard? board;
  final Failure? failure;
  final ResultsReopenStatus reopen;
  final ResultsReopenFailure? reopenFailure;
  final String? reopenMessage;

  /// Le code de la cible que la dernière réouverture a rouverte.
  final String? reopenedCode;

  const ResultsClosureState({
    this.status = ResultsClosureStatus.initial,
    this.board,
    this.failure,
    this.reopen = ResultsReopenStatus.idle,
    this.reopenFailure,
    this.reopenMessage,
    this.reopenedCode,
  });

  ResultsClosureState copyWith({
    ResultsClosureStatus? status,
    ResultsClosureBoard? board,
    Failure? failure,
    ResultsReopenStatus? reopen,
    ResultsReopenFailure? reopenFailure,
    String? reopenMessage,
    String? reopenedCode,
  }) => ResultsClosureState(
    status: status ?? this.status,
    board: board ?? this.board,
    failure: failure,
    reopen: reopen ?? this.reopen,
    reopenFailure: reopenFailure,
    reopenMessage: reopenMessage,
    reopenedCode: reopenedCode,
  );

  @override
  List<Object?> get props => [
    status,
    board,
    failure,
    reopen,
    reopenFailure,
    reopenMessage,
    reopenedCode,
  ];
}

/// Le bloc Clôture : la préparation de toute l'école (R18), l'historique, et
/// la réouverture (R20) — synchrone, une transaction côté serveur.
class ResultsClosureCubit extends Cubit<ResultsClosureState> {
  final ResultsDashboardRepository _repository;
  String? _year;
  int _ticket = 0;

  ResultsClosureCubit(this._repository) : super(const ResultsClosureState());

  Future<void> load(String academicYearId) async {
    final ticket = ++_ticket;
    _year = academicYearId;
    emit(
      state.copyWith(
        status: ResultsClosureStatus.loading,
        board: state.board,
        reopen: state.reopen,
        reopenedCode: state.reopenedCode,
      ),
    );
    final result = await _repository.closureBoard(academicYearId);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        ResultsClosureState(
          status: ResultsClosureStatus.failure,
          failure: failure,
          reopen: state.reopen,
          reopenedCode: state.reopenedCode,
        ),
      ),
      (board) => emit(
        state.copyWith(
          status: ResultsClosureStatus.success,
          board: board,
          reopen: state.reopen,
          reopenedCode: state.reopenedCode,
        ),
      ),
    );
  }

  Future<void> refresh() async {
    final year = _year;
    if (year != null) await load(year);
  }

  /// Rouvre [cibleKey] ; le même [gesteId] rejoue sans rien refaire.
  Future<bool> reopen({
    required String cibleKey,
    required String code,
    required String motif,
    required String gesteId,
  }) async {
    final year = _year;
    if (year == null || state.reopen == ResultsReopenStatus.sending) {
      return false;
    }
    emit(
      state.copyWith(
        reopen: ResultsReopenStatus.sending,
        reopenedCode: state.reopenedCode,
      ),
    );
    final result = await _repository.reopen(
      academicYearId: year,
      cibleKey: cibleKey,
      motif: motif,
      gesteId: gesteId,
    );
    if (isClosed) return false;
    if (result.fold(
      (f) => reopenFailureOf(f) == ResultsReopenFailure.network,
      (_) => false,
    )) {
      final done = await _reopenedAnyway(year, cibleKey, code);
      if (isClosed) return false;
      if (done) return true;
    }
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            reopen: ResultsReopenStatus.failure,
            reopenFailure: reopenFailureOf(failure),
            reopenMessage: failure is ApiErrorDetails
                ? failure.serverMessage
                : null,
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(reopen: ResultsReopenStatus.done, reopenedCode: code),
        );
        // L'historique et la préparation suivent la réouverture.
        load(year);
        return true;
      },
    );
  }

  /// La réponse s'est perdue, mais le serveur a pu rouvrir : son état le dit.
  /// Sans quoi l'écran garderait close une cible qui ne l'est plus.
  Future<bool> _reopenedAnyway(
    String year,
    String cibleKey,
    String code,
  ) async {
    final reread = await _repository.closureBoard(year);
    if (isClosed) return false;
    return reread.fold((_) => false, (board) {
      if (board.lignes.any((l) => l.rouvrable?.cibleKey == cibleKey)) {
        return false;
      }
      emit(
        state.copyWith(
          status: ResultsClosureStatus.success,
          board: board,
          reopen: ResultsReopenStatus.done,
          reopenedCode: code,
        ),
      );
      return true;
    });
  }

  /// Déclare un cours « sans examen », puis relit la préparation. Rend l'échec,
  /// ou `null`.
  Future<Failure?> declareWithoutExam(
    ResultsMissingExam exam, {
    String? motif,
  }) async {
    final result = await _repository.declareWithoutExam(exam, motif: motif);
    if (isClosed) return null;
    // Refusé, l'état a pu changer ailleurs : on relit aussi.
    await refresh();
    return result.fold((failure) => failure, (_) => null);
  }

  /// Annule un « sans examen », puis relit la préparation. Rend l'échec, ou
  /// `null`.
  Future<Failure?> restoreExam(ResultsMissingExam exam) async {
    final result = await _repository.restoreExam(exam);
    if (isClosed) return null;
    await refresh();
    return result.fold((failure) => failure, (_) => null);
  }

  /// La modale se referme : l'issue d'une réouverture ratée s'efface.
  void clearReopen() => emit(state.copyWith(reopen: ResultsReopenStatus.idle));

  static ResultsReopenFailure reopenFailureOf(Failure failure) =>
      switch (failure) {
        ApiValidationFailure(detailCode: 'NOT_LAST_CLOSED') =>
          ResultsReopenFailure.notLast,
        ApiValidationFailure(detailCode: 'BULLETIN_PUBLISHED') =>
          ResultsReopenFailure.published,
        ApiValidationFailure(detailCode: 'MOTIF_REQUIRED') =>
          ResultsReopenFailure.motifRequired,
        UnauthorizedFailure() => ResultsReopenFailure.forbidden,
        NetworkFailure() => ResultsReopenFailure.network,
        _ => ResultsReopenFailure.refused,
      };
}
