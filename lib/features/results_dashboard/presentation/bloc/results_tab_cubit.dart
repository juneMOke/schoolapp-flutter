import 'package:flutter_bloc/flutter_bloc.dart';

/// Les trois parties du tableau de bord (R4), dans leur ordre à l'écran.
enum ResultsTab {
  filling('remplissage'),
  stats('statistiques'),
  closing('cloture');

  const ResultsTab(this.word);

  /// Le mot de l'adresse (`?vue=…`).
  final String word;

  static ResultsTab? fromWord(String? word) {
    for (final tab in values) {
      if (tab.word == word) return tab;
    }
    return null;
  }
}

/// L'onglet choisi ; `null` tant que personne n'a choisi : la page ouvre
/// alors le Remplissage si une période est en cours, sinon les Statistiques.
class ResultsTabCubit extends Cubit<ResultsTab?> {
  ResultsTabCubit() : super(null);

  void select(ResultsTab? tab) => emit(tab);
}
