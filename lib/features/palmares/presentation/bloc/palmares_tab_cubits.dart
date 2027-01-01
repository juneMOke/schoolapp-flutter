import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

enum PalmaresFetchStatus { idle, loading, success, failure }

class PalmaresFetchState<Q, T> extends Equatable {
  final PalmaresFetchStatus status;
  final Q? query;
  final T? value;
  final Failure? failure;

  const PalmaresFetchState({
    this.status = PalmaresFetchStatus.idle,
    this.query,
    this.value,
    this.failure,
  });

  @override
  List<Object?> get props => [status, query, value, failure];
}

/// Un onglet qui lit une réponse du serveur pour une question : un seul
/// appel en vol compte, une réponse arrivée après un changement de question
/// est jetée. La question déjà chargée ou en cours n'est pas redemandée.
abstract class PalmaresFetchCubit<Q, T>
    extends Cubit<PalmaresFetchState<Q, T>> {
  int _ticket = 0;

  PalmaresFetchCubit() : super(PalmaresFetchState<Q, T>());

  Future<Either<Failure, T>> fetch(Q query);

  Future<void> ensure(Q query) {
    final settled =
        state.status == PalmaresFetchStatus.loading ||
        state.status == PalmaresFetchStatus.success;
    if (settled && state.query == query) return Future.value();
    return load(query);
  }

  Future<void> retry() {
    final query = state.query;
    return query == null ? Future.value() : load(query);
  }

  /// Oublie la réponse : l'onglet la redemandera à sa prochaine ouverture.
  void forget() {
    _ticket++;
    emit(PalmaresFetchState<Q, T>());
  }

  Future<void> load(Q query) async {
    final ticket = ++_ticket;
    emit(
      PalmaresFetchState<Q, T>(
        status: PalmaresFetchStatus.loading,
        query: query,
        // La réponse reste le temps d'une relecture ; celle d'une autre
        // question, jamais : elle passerait sous le nouveau titre.
        value: state.query == query ? state.value : null,
      ),
    );
    final result = await fetch(query);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => PalmaresFetchState<Q, T>(
          status: PalmaresFetchStatus.failure,
          query: query,
          failure: failure,
        ),
        (value) => PalmaresFetchState<Q, T>(
          status: PalmaresFetchStatus.success,
          query: query,
          value: value,
        ),
      ),
    );
  }
}

/// Une question au périmètre : l'année et la question du bandeau.
typedef PalmaresScopeQuery = ({
  String academicYearId,
  ResultsQuestion question,
});

/// L'onglet Grille des notes : une classe, la cible du bandeau.
class PalmaresGridCubit extends PalmaresFetchCubit<PalmaresQuery, Palmares> {
  final PalmaresRepository _repository;

  PalmaresGridCubit(this._repository);

  @override
  Future<Either<Failure, Palmares>> fetch(PalmaresQuery query) =>
      _repository.grid(query);
}

/// L'onglet Par branche (classe ou niveau).
class PalmaresBranchesCubit
    extends PalmaresFetchCubit<PalmaresScopeQuery, PalmaresBranches> {
  final PalmaresRepository _repository;

  PalmaresBranchesCubit(this._repository);

  @override
  Future<Either<Failure, PalmaresBranches>> fetch(PalmaresScopeQuery q) =>
      _repository.branches(q.academicYearId, q.question);
}

/// L'onglet Meilleurs élèves (`academics.stats.read`).
class PalmaresLeadersCubit
    extends PalmaresFetchCubit<PalmaresScopeQuery, PalmaresLeaders> {
  final PalmaresRepository _repository;

  PalmaresLeadersCubit(this._repository);

  @override
  Future<Either<Failure, PalmaresLeaders>> fetch(PalmaresScopeQuery q) =>
      _repository.leaders(q.academicYearId, q.question);
}
