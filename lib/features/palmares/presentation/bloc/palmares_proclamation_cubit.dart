import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

enum PalmaresLoadStatus { initial, loading, success, failure }

class PalmaresProclamationState extends Equatable {
  final PalmaresLoadStatus status;
  final String? academicYearId;

  /// La question **demandée** ; ce que les chiffres décrivent se lit sur
  /// `proclamation.entete`.
  final ResultsQuestion question;

  /// Remplacée par le défaut du serveur : l'adresse se corrige sans entrée
  /// d'historique.
  final bool corrected;
  final PalmaresProclamation? proclamation;
  final Failure? failure;

  /// Change à chaque réponse : l'arrivée rejoue son animation.
  final int generation;

  const PalmaresProclamationState({
    this.status = PalmaresLoadStatus.initial,
    this.academicYearId,
    this.question = ResultsQuestion.opening,
    this.corrected = false,
    this.proclamation,
    this.failure,
    this.generation = 0,
  });

  /// La question à laquelle les chiffres affichés répondent.
  ResultsQuestion get answered =>
      proclamation?.entete.base.question ?? question;

  /// La classe de la page ; `null` tant qu'aucune n'est choisie.
  String? get classroomId =>
      question.scope == ResultsScope.classroom ? question.scopeId : null;

  /// La cible à garder d'une classe à l'autre : celle des chiffres affichés.
  String? get shownCible => status == PalmaresLoadStatus.success
      ? proclamation?.entete.base.cibleKey
      : question.cibleKey;

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    question,
    corrected,
    proclamation,
    failure,
    generation,
  ];
}

/// Le bandeau et l'onglet Par classe. Un seul appel en vol compte ; une
/// cible non offerte (`422 CIBLE_NOT_OFFERED`) repart sur le défaut nommé
/// par le serveur — une fois, jamais en boucle.
class PalmaresProclamationCubit extends Cubit<PalmaresProclamationState> {
  static const cibleNotOffered = 'CIBLE_NOT_OFFERED';

  final PalmaresRepository _repository;
  int _ticket = 0;

  PalmaresProclamationCubit(this._repository)
    : super(const PalmaresProclamationState());

  Future<void> load(
    String academicYearId,
    ResultsQuestion question, {
    bool corrected = false,
  }) async {
    final ticket = ++_ticket;
    final asked = question.isWellFormed ? question : ResultsQuestion.opening;
    emit(
      PalmaresProclamationState(
        status: PalmaresLoadStatus.loading,
        academicYearId: academicYearId,
        question: asked,
        corrected: corrected,
        // La même classe garde sa liste le temps du chargement ; une autre
        // classe n'est jamais montrée sous le nom de la première.
        proclamation:
            state.academicYearId == academicYearId &&
                state.answered.scopeId == asked.scopeId
            ? state.proclamation
            : null,
        generation: state.generation,
      ),
    );
    final result = await _repository.proclamation(academicYearId, asked);
    if (isClosed || ticket != _ticket) return;
    final fallback = result.fold((f) => fallbackOf(f, asked), (_) => null);
    if (fallback != null && !corrected && fallback != asked) {
      return load(academicYearId, fallback, corrected: true);
    }
    result.fold(
      (failure) => emit(
        PalmaresProclamationState(
          status: PalmaresLoadStatus.failure,
          academicYearId: academicYearId,
          question: asked,
          corrected: corrected,
          failure: failure,
          generation: state.generation,
        ),
      ),
      (value) {
        final answered = asked.answeredBy(value.entete.base.question);
        emit(
          PalmaresProclamationState(
            status: PalmaresLoadStatus.success,
            academicYearId: academicYearId,
            question: answered,
            corrected: corrected || answered != asked,
            proclamation: value,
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

  /// [load], sauf si cette question est déjà chargée ou en cours.
  Future<void> ensure(String academicYearId, ResultsQuestion question) {
    final settled =
        state.status == PalmaresLoadStatus.loading ||
        state.status == PalmaresLoadStatus.success;
    if (settled &&
        state.academicYearId == academicYearId &&
        (state.question == question ||
            // Pendant un chargement, les chiffres affichés sont encore ceux
            // de la question d'avant : ils ne répondent à rien.
            (state.status == PalmaresLoadStatus.success &&
                state.answered == question))) {
      return Future.value();
    }
    return load(academicYearId, question);
  }

  /// Le défaut nommé par un `422 CIBLE_NOT_OFFERED`, sinon `null`. Sans
  /// périmètre nommé, la cible par défaut s'applique au périmètre demandé.
  static ResultsQuestion? fallbackOf(Failure failure, ResultsQuestion asked) {
    if (failure is! ApiValidationFailure ||
        failure.detailCode != cibleNotOffered) {
      return null;
    }
    final details = failure.details ?? const {};
    final key = details['defaultCibleKey'];
    final scope = ResultsScope.fromWire(details['defaultScope']);
    final scopeId = details['defaultScopeId'];
    if (key is! String && scope == null) return null;
    final fallback = scope == null
        ? asked.withCible(key as String)
        : ResultsQuestion(
            cibleKey: key is String ? key : null,
            scope: scope,
            scopeId: scopeId is String ? scopeId : null,
          );
    return fallback.isWellFormed ? fallback : null;
  }
}
