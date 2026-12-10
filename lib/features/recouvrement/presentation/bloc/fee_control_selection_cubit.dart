import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/selection_sets.dart';

/// Ce que le percepteur **désigne** pendant sa séance : les élèves cochés, et
/// ceux dont la marque « à renvoyer » compte encore.
///
/// Deux ensembles, deux sources :
///
///  - [selected] n'a de sens que dans son périmètre. Changer de frais, de
///    classe, de situation ou de plancher la vide — une sélection faite sur une
///    population n'en désigne pas une autre.
///  - [marked] n'est qu'un **miroir** des marques enregistrées (Recouvrement
///    v3, § 2.1) : la page le recopie de `RecoveryFollowUpCubit` ([showMarks]),
///    qui seul les écrit. Les widgets de la page le lisent ici, sans connaître
///    le suivi.
class FeeControlSelectionState extends Equatable {
  final Set<String> selected;
  final Set<String> marked;

  const FeeControlSelectionState({
    this.selected = const <String>{},
    this.marked = const <String>{},
  });

  bool get hasSelection => selected.isNotEmpty;

  bool get hasMarks => marked.isNotEmpty;

  @override
  List<Object?> get props => [selected, marked];
}

class FeeControlSelectionCubit extends Cubit<FeeControlSelectionState> {
  FeeControlSelectionCubit() : super(const FeeControlSelectionState());

  void toggle(String studentId) => emit(
    FeeControlSelectionState(
      selected: SelectionSets.toggled(state.selected, studentId),
      marked: state.marked,
    ),
  );

  /// Coche **toute la page visible**, ou la décoche si elle l'est déjà en
  /// entier. Le geste ne porte jamais au-delà des lignes affichées : cocher
  /// vingt et un élèves d'un clic sur une page qui en montre dix ferait signer
  /// une liste qu'on n'a pas lue.
  void togglePage(Iterable<String> pageIds) {
    if (pageIds.isEmpty) return;
    emit(
      FeeControlSelectionState(
        selected: SelectionSets.pageToggled(state.selected, pageIds),
        marked: state.marked,
      ),
    );
  }

  void clearSelection() {
    if (state.selected.isEmpty) return;
    emit(FeeControlSelectionState(marked: state.marked));
  }

  /// Recopie les marques qui comptent encore, lues par le suivi.
  void showMarks(Set<String> marked) {
    if (state.marked.length == marked.length &&
        state.marked.containsAll(marked)) {
      return;
    }
    emit(FeeControlSelectionState(selected: state.selected, marked: marked));
  }
}
