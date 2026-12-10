import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';

/// Ce que la liste des élèves montre : vue, filtres, recherche dans la
/// classe et tri. Local : rien ne part au serveur.
class ClassResultsViewCubit extends Cubit<ClassResultsFilters> {
  ClassResultsViewCubit() : super(const ClassResultsFilters());

  /// Les filtres d'une adresse ; la recherche et le tri locaux restent.
  void apply(ClassResultsFilters filters) {
    final next = state.copyWith(
      tab: filters.tab,
      outcome: filters.outcome,
      gender: filters.gender,
      bucket: () => filters.bucket,
    );
    if (next != state) emit(next);
  }

  void tab(ClassResultsTab tab) => emit(state.copyWith(tab: tab));

  void outcome(ClassResultsOutcome outcome) =>
      emit(state.copyWith(outcome: outcome));

  void gender(ClassResultsGender gender) =>
      emit(state.copyWith(gender: gender));

  /// Une barre de la répartition : le classement, sur cette tranche (I6).
  void bucket(String? tranche) => emit(
    state.copyWith(
      bucket: () => tranche,
      tab: tranche == null ? null : ClassResultsTab.ranking,
    ),
  );

  void query(String text) => emit(state.copyWith(query: text));

  void sortBy(String column) =>
      emit(state.copyWith(sort: state.sort.toggled(column)));

  /// « Retirer les filtres ».
  void clearFilters() =>
      emit(ClassResultsFilters(tab: state.tab, sort: state.sort));

  /// Changement de classe (I1) : filtres remis à zéro, la vue reste.
  void reset() => emit(state.cleared());
}
