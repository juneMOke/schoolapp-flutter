import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

enum ClassResultsTab { ranking, courses }

/// Les filtres rapides du classement (R7).
enum ClassResultsOutcome { all, support, rising, falling, unranked }

/// Ce que la liste montre : la vue et le filtre (dans l'adresse), la
/// recherche (locale). Rien n'est recalculé : on choisit parmi les lignes du
/// serveur, dans son ordre.
class ClassResultsFilters extends Equatable {
  final ClassResultsTab tab;
  final ClassResultsOutcome outcome;
  final String query;

  const ClassResultsFilters({
    this.tab = ClassResultsTab.ranking,
    this.outcome = ClassResultsOutcome.all,
    this.query = '',
  });

  ClassResultsFilters copyWith({
    ClassResultsTab? tab,
    ClassResultsOutcome? outcome,
    String? query,
  }) => ClassResultsFilters(
    tab: tab ?? this.tab,
    outcome: outcome ?? this.outcome,
    query: query ?? this.query,
  );

  /// Filtres remis à zéro (changement de classe) ; la vue reste.
  ClassResultsFilters cleared() => ClassResultsFilters(tab: tab);

  /// Les filtres offerts : sans étape précédente, ni progrès ni baisse ;
  /// « Non classés » seulement s'il y en a.
  static List<ClassResultsOutcome> offered(ClassResults page) => [
    ClassResultsOutcome.all,
    ClassResultsOutcome.support,
    if (page.entete.comparaison != null) ...[
      ClassResultsOutcome.rising,
      ClassResultsOutcome.falling,
    ],
    if (page.eleves.any((s) => s.nonClasse)) ClassResultsOutcome.unranked,
  ];

  /// Le filtre qui s'applique vraiment : un filtre que l'étape n'offre pas
  /// vaut « Tous », pour ne jamais vider la liste sans le dire.
  ClassResultsOutcome effective(ClassResults page) =>
      offered(page).contains(outcome) ? outcome : ClassResultsOutcome.all;

  static bool keeps(
    ClassResultsOutcome outcome,
    ClassResultsStudent s,
    int seuil,
  ) {
    final delta = s.nonClasse ? null : s.evolution?.deltaPts;
    return switch (outcome) {
      ClassResultsOutcome.all => true,
      ClassResultsOutcome.support =>
        !s.nonClasse && s.pourcentage != null && s.pourcentage! < seuil,
      ClassResultsOutcome.rising => delta != null && delta > 0,
      ClassResultsOutcome.falling => delta != null && delta < 0,
      ClassResultsOutcome.unranked => s.nonClasse,
    };
  }

  static int count(ClassResultsOutcome outcome, ClassResults page) =>
      page.eleves.where((s) => keeps(outcome, s, page.entete.seuil)).length;

  /// Les lignes montrées : l'ordre du serveur (place puis nom), les non
  /// classés toujours en fin.
  List<ClassResultsStudent> apply(ClassResults page) {
    final outcome = effective(page);
    final needle = SearchNormalizationHelper.normalize(query.trim());
    bool keep(ClassResultsStudent s) =>
        keeps(outcome, s, page.entete.seuil) &&
        (needle.isEmpty ||
            SearchNormalizationHelper.normalize(
              s.identite.fullName,
            ).contains(needle));
    return [
      for (final s in page.eleves)
        if (!s.nonClasse && keep(s)) s,
      for (final s in page.eleves)
        if (s.nonClasse && keep(s)) s,
    ];
  }

  @override
  List<Object?> get props => [tab, outcome, query];
}
