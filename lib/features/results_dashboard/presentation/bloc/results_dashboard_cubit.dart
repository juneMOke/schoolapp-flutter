import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_fallback.dart';

enum ResultsDashboardStatus { initial, loading, success, failure }

class ResultsDashboardState extends Equatable {
  final ResultsDashboardStatus status;
  final String? academicYearId;

  /// La question **demandée** — elle bouge avant les chiffres ; ce qu'ils
  /// décrivent se lit sur `dashboard.entete`.
  final ResultsQuestion question;

  /// La question a été remplacée par le défaut du serveur (cible non offerte
  /// au périmètre) : l'adresse se corrige sans entrée d'historique.
  final bool corrected;
  final ResultsDashboard? dashboard;
  final Failure? failure;

  /// Change à chaque réponse : les chiffres rejouent leur animation.
  final int generation;

  const ResultsDashboardState({
    this.status = ResultsDashboardStatus.initial,
    this.academicYearId,
    this.question = ResultsQuestion.opening,
    this.corrected = false,
    this.dashboard,
    this.failure,
    this.generation = 0,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    question,
    corrected,
    dashboard,
    failure,
    generation,
  ];
}

/// La page entière. Un seul appel en vol compte : une réponse arrivée après
/// un changement de cible ou de périmètre est jetée.
///
/// Une cible non offerte (`422 CIBLE_NOT_OFFERED`, adresse périmée, rythme
/// mixte à l'école) n'est pas une erreur : la page repart sur le défaut que
/// le serveur nomme dans la même réponse — une fois, jamais en boucle.
class ResultsDashboardCubit extends Cubit<ResultsDashboardState> {
  final ResultsDashboardRepository _repository;
  int _ticket = 0;

  ResultsDashboardCubit(this._repository)
    : super(const ResultsDashboardState());

  Future<void> load(
    String academicYearId,
    ResultsQuestion question, {
    bool corrected = false,
  }) async {
    final ticket = ++_ticket;
    final asked = question.isWellFormed ? question : ResultsQuestion.opening;
    // Relire la même question garde ses chiffres : la copie n'y ajoute rien.
    final shown =
        state.academicYearId == academicYearId &&
        state.dashboard != null &&
        (state.question == asked || state.dashboard!.entete.question == asked);
    emit(
      ResultsDashboardState(
        status: ResultsDashboardStatus.loading,
        academicYearId: academicYearId,
        question: asked,
        corrected: corrected,
        // Les chiffres précédents restent le temps du chargement : rien ne
        // clignote à vide, la frise garde sa place.
        dashboard: state.academicYearId == academicYearId
            ? state.dashboard
            : null,
        generation: state.generation,
      ),
    );
    if (!shown) {
      final copy = await _repository.lastDashboard(academicYearId, asked);
      if (isClosed || ticket != _ticket) return;
      if (copy != null) {
        emit(
          ResultsDashboardState(
            status: ResultsDashboardStatus.loading,
            academicYearId: academicYearId,
            question: asked,
            corrected: corrected,
            dashboard: copy,
            generation: state.generation,
          ),
        );
      }
    }
    final result = await _repository.dashboard(academicYearId, asked);
    if (isClosed || ticket != _ticket) return;
    final fallback = result.fold(
      (f) => ResultsFallback.of(f, asked),
      (_) => null,
    );
    if (fallback != null && !corrected && fallback != asked) {
      return load(academicYearId, fallback, corrected: true);
    }
    result.fold(
      (failure) => emit(
        ResultsDashboardState(
          status: ResultsDashboardStatus.failure,
          academicYearId: academicYearId,
          question: asked,
          corrected: corrected,
          failure: failure,
          generation: state.generation,
        ),
      ),
      (dashboard) {
        final answered = asked.answeredBy(dashboard.entete.question);
        emit(
          ResultsDashboardState(
            status: ResultsDashboardStatus.success,
            academicYearId: academicYearId,
            question: answered,
            corrected: corrected || answered != asked,
            dashboard: dashboard,
            generation: state.generation + 1,
          ),
        );
      },
    );
  }

  Future<void> retry() {
    final year = state.academicYearId;
    if (year == null) return Future.value();
    return load(year, state.question);
  }

  /// [load], sauf si cette question est déjà chargée ou en cours : un retour
  /// arrière qui ne change rien ne recharge pas la page.
  Future<void> ensure(String academicYearId, ResultsQuestion question) {
    final settled =
        state.status == ResultsDashboardStatus.loading ||
        state.status == ResultsDashboardStatus.success;
    if (settled &&
        state.academicYearId == academicYearId &&
        (state.question == question ||
            state.dashboard?.entete.question == question)) {
      return Future.value();
    }
    return load(academicYearId, question);
  }
}
