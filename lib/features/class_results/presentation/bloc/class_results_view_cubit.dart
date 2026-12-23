import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';

/// Ce que la liste des élèves montre : vue, filtre et recherche dans
/// la classe. Local : rien ne part au serveur.
class ClassResultsViewCubit extends Cubit<ClassResultsFilters> {
  ClassResultsViewCubit() : super(const ClassResultsFilters());

  /// Les filtres d'une adresse ; la recherche locale reste.
  void apply(ClassResultsFilters filters) {
    final next = state.copyWith(tab: filters.tab, outcome: filters.outcome);
    if (next != state) emit(next);
  }

  void tab(ClassResultsTab tab) => emit(state.copyWith(tab: tab));

  void outcome(ClassResultsOutcome outcome) =>
      emit(state.copyWith(outcome: outcome));

  void query(String text) => emit(state.copyWith(query: text));

  /// Changement de classe (I1) : filtres remis à zéro, la vue reste.
  void reset() => emit(state.cleared());
}
