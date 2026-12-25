import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_fallback.dart';

class ResultsFillingState extends Equatable {
  final bool loading;
  final String? academicYearId;

  /// Le périmètre demandé ; jamais de cible : le remplissage décrit toujours
  /// l'étape à saisir, pas celle qu'on a choisie pour les statistiques.
  final ResultsQuestion? question;
  final ResultsFilling? filling;
  final Failure? failure;

  const ResultsFillingState({
    this.loading = false,
    this.academicYearId,
    this.question,
    this.filling,
    this.failure,
  });

  @override
  List<Object?> get props => [
    loading,
    academicYearId,
    question,
    filling,
    failure,
  ];
}

/// L'onglet « Remplissage des notes » (R5 à R7). Une réponse arrivée après un
/// changement de périmètre est jetée.
class ResultsFillingCubit extends Cubit<ResultsFillingState> {
  final ResultsDashboardRepository _repository;
  int _ticket = 0;

  ResultsFillingCubit(this._repository) : super(const ResultsFillingState());

  /// [load], sauf si ce périmètre est déjà là ou en route.
  Future<void> ensure(String academicYearId, ResultsQuestion question) {
    if (state.academicYearId == academicYearId &&
        state.question == question &&
        state.failure == null) {
      return Future.value();
    }
    return load(academicYearId, question);
  }

  Future<void> refresh() {
    final (year, question) = (state.academicYearId, state.question);
    if (year == null || question == null) return Future.value();
    return load(year, question);
  }

  Future<void> load(String academicYearId, ResultsQuestion question) async {
    final ticket = ++_ticket;
    // Relire le même périmètre garde ses chiffres : la copie n'y ajoute rien.
    final shown =
        state.academicYearId == academicYearId &&
        state.question == question &&
        state.filling != null;
    emit(
      ResultsFillingState(
        loading: true,
        academicYearId: academicYearId,
        question: question,
        // L'ancien contenu reste le temps du chargement : rien ne clignote.
        filling: state.academicYearId == academicYearId ? state.filling : null,
      ),
    );
    if (!shown) {
      final copy = await _repository.lastFilling(academicYearId, question);
      if (isClosed || ticket != _ticket) return;
      if (copy != null) {
        emit(
          ResultsFillingState(
            loading: true,
            academicYearId: academicYearId,
            question: question,
            filling: copy,
          ),
        );
      }
    }
    var result = await _repository.filling(academicYearId, question);
    // Rythmes mixtes à l'école : le serveur nomme le cycle à montrer. Une
    // fois, jamais en boucle.
    final fallback = result.fold(
      (f) => ResultsFallback.of(f, question),
      (_) => null,
    );
    if (fallback != null && fallback != question) {
      if (isClosed || ticket != _ticket) return;
      result = await _repository.filling(academicYearId, fallback);
    }
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => ResultsFillingState(
          academicYearId: academicYearId,
          question: question,
          failure: failure,
        ),
        (filling) => ResultsFillingState(
          academicYearId: academicYearId,
          question: question,
          filling: filling,
        ),
      ),
    );
  }
}
