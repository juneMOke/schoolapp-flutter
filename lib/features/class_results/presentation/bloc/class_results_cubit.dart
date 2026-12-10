import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';

enum ClassResultsStatus { initial, loading, success, failure }

class ClassResultsState extends Equatable {
  final ClassResultsStatus status;
  final String? academicYearId;
  final String? classroomId;

  /// La cible **demandée** (`null` = défaut du serveur). Ce que les chiffres
  /// décrivent se lit sur `results.entete.cibleKey`.
  final String? cibleKey;

  /// La cible demandée a été remplacée par le défaut du serveur : l'adresse
  /// se corrige sans entrée d'historique.
  final bool corrected;
  final ClassResults? results;
  final Failure? failure;

  /// Change à chaque réponse : les entrées rejouent.
  final int generation;

  const ClassResultsState({
    this.status = ClassResultsStatus.initial,
    this.academicYearId,
    this.classroomId,
    this.cibleKey,
    this.corrected = false,
    this.results,
    this.failure,
    this.generation = 0,
  });

  bool get loading => status == ClassResultsStatus.loading;

  /// La cible affichée, sinon la cible demandée.
  String? get shownCible => results?.entete.cibleKey ?? cibleKey;

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    classroomId,
    cibleKey,
    corrected,
    results,
    failure,
    generation,
  ];
}

/// La page d'une classe. Un seul appel en vol compte : une réponse arrivée
/// après un changement de classe ou de cible est jetée.
///
/// `422 CIBLE_NOT_OFFERED` (adresse périmée, autre rythme) n'est pas une
/// erreur : la page repart sur `details.defaultCibleKey` — une fois.
class ClassResultsCubit extends Cubit<ClassResultsState> {
  static const cibleNotOffered = 'CIBLE_NOT_OFFERED';

  final ClassResultsRepository _repository;
  int _ticket = 0;

  ClassResultsCubit(this._repository) : super(const ClassResultsState());

  Future<void> load(
    String academicYearId,
    String classroomId,
    String? cibleKey, {
    bool corrected = false,
  }) async {
    final ticket = ++_ticket;
    final sameClass =
        state.academicYearId == academicYearId &&
        state.classroomId == classroomId;
    emit(
      ClassResultsState(
        status: ClassResultsStatus.loading,
        academicYearId: academicYearId,
        classroomId: classroomId,
        cibleKey: cibleKey,
        corrected: corrected,
        // Même classe : les chiffres restent le temps du chargement. Autre
        // classe : squelettes, jamais les élèves d'une autre classe.
        results: sameClass ? state.results : null,
        generation: state.generation,
      ),
    );
    final result = await _repository.classResults(
      academicYearId: academicYearId,
      classroomId: classroomId,
      cibleKey: cibleKey,
    );
    if (isClosed || ticket != _ticket) return;
    final fallback = result.fold(_fallbackOf, (_) => null);
    if (fallback != null && !corrected && fallback != cibleKey) {
      return load(academicYearId, classroomId, fallback, corrected: true);
    }
    result.fold(
      (failure) => emit(
        ClassResultsState(
          status: ClassResultsStatus.failure,
          academicYearId: academicYearId,
          classroomId: classroomId,
          cibleKey: cibleKey,
          corrected: corrected,
          failure: failure,
          generation: state.generation,
        ),
      ),
      (results) => emit(
        ClassResultsState(
          status: ClassResultsStatus.success,
          academicYearId: academicYearId,
          classroomId: classroomId,
          cibleKey: cibleKey,
          corrected: corrected,
          results: results,
          generation: state.generation + 1,
        ),
      ),
    );
  }

  Future<void> retry() {
    final year = state.academicYearId;
    final room = state.classroomId;
    if (year == null || room == null) return Future.value();
    return load(year, room, state.cibleKey);
  }

  /// [load], sauf si cette question est déjà chargée ou en cours : un retour
  /// arrière qui ne change rien ne recharge pas la page.
  Future<void> ensure(
    String academicYearId,
    String classroomId,
    String? cibleKey,
  ) {
    final settled =
        state.status == ClassResultsStatus.loading ||
        state.status == ClassResultsStatus.success;
    if (settled &&
        state.academicYearId == academicYearId &&
        state.classroomId == classroomId &&
        (state.cibleKey == cibleKey ||
            (cibleKey != null && state.results?.entete.cibleKey == cibleKey))) {
      return Future.value();
    }
    return load(academicYearId, classroomId, cibleKey);
  }

  static String? _fallbackOf(Failure failure) {
    if (failure is! ApiValidationFailure ||
        failure.detailCode != cibleNotOffered) {
      return null;
    }
    final key = (failure.details ?? const {})['defaultCibleKey'];
    return key is String && key.isNotEmpty ? key : null;
  }
}
