import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';

enum ClassResultsTab { ranking, courses }

enum ClassResultsOutcome { all, pass, fail, unranked }

enum ClassResultsGender { all, girls, boys }

/// La colonne de tri : le rang (défaut), le nom, ou une colonne du serveur.
class ClassResultsSort extends Equatable {
  static const place = '#place';
  static const name = '#name';

  final String key;
  final bool descending;

  const ClassResultsSort({this.key = place, this.descending = false});

  /// Un pourcentage se trie du plus haut au plus bas d'abord.
  ClassResultsSort toggled(String column) => column == key
      ? ClassResultsSort(key: key, descending: !descending)
      : ClassResultsSort(
          key: column,
          descending: column != name && column != place,
        );

  @override
  List<Object?> get props => [key, descending];
}

/// Ce que la liste montre : vue, filtres (dans l'adresse), recherche et tri
/// (locaux). Rien n'est recalculé : on choisit parmi les lignes du serveur.
class ClassResultsFilters extends Equatable {
  final ClassResultsTab tab;
  final ClassResultsOutcome outcome;
  final ClassResultsGender gender;

  /// « 40-49 » : une tranche de la répartition.
  final String? bucket;
  final String query;
  final ClassResultsSort sort;

  const ClassResultsFilters({
    this.tab = ClassResultsTab.ranking,
    this.outcome = ClassResultsOutcome.all,
    this.gender = ClassResultsGender.all,
    this.bucket,
    this.query = '',
    this.sort = const ClassResultsSort(),
  });

  bool get narrowed =>
      outcome != ClassResultsOutcome.all ||
      gender != ClassResultsGender.all ||
      bucket != null ||
      query.trim().isNotEmpty;

  ClassResultsFilters copyWith({
    ClassResultsTab? tab,
    ClassResultsOutcome? outcome,
    ClassResultsGender? gender,
    String? Function()? bucket,
    String? query,
    ClassResultsSort? sort,
  }) => ClassResultsFilters(
    tab: tab ?? this.tab,
    outcome: outcome ?? this.outcome,
    gender: gender ?? this.gender,
    bucket: bucket == null ? this.bucket : bucket(),
    query: query ?? this.query,
    sort: sort ?? this.sort,
  );

  /// Filtres remis à zéro (changement de classe) ; la vue reste.
  ClassResultsFilters cleared() => ClassResultsFilters(tab: tab);

  /// Les lignes montrées, dans l'ordre : les non classés toujours en fin.
  List<ClassResultsStudent> apply(ClassResults page) {
    final seuil = page.entete.seuil;
    final range = _range(page.repartition);
    final needle = SearchNormalizationHelper.normalize(query.trim());
    bool keep(ClassResultsStudent s) {
      final pct = s.pourcentage;
      final byOutcome = switch (outcome) {
        ClassResultsOutcome.all => true,
        ClassResultsOutcome.pass => !s.nonClasse && pct != null && pct >= seuil,
        ClassResultsOutcome.fail => !s.nonClasse && pct != null && pct < seuil,
        ClassResultsOutcome.unranked => s.nonClasse,
      };
      final byGender = switch (gender) {
        ClassResultsGender.all => true,
        ClassResultsGender.girls =>
          s.identite.genre == ClassroomMemberGender.female,
        ClassResultsGender.boys =>
          s.identite.genre == ClassroomMemberGender.male,
      };
      final byBucket =
          range == null ||
          (pct != null && !s.nonClasse && pct >= range.$1 && pct < range.$2);
      final byName =
          needle.isEmpty ||
          SearchNormalizationHelper.normalize(
            s.identite.fullName,
          ).contains(needle);
      return byOutcome && byGender && byBucket && byName;
    }

    // `List.sort` n'est pas stable : à égalité, l'ordre du serveur (place
    // puis nom, §3) départage, comme sur le classement imprimé.
    final arrival = {for (final (i, s) in page.eleves.indexed) s.studentId: i};
    int served(ClassResultsStudent a, ClassResultsStudent b) =>
        (arrival[a.studentId] ?? 0).compareTo(arrival[b.studentId] ?? 0);
    final ranked =
        [
          for (final s in page.eleves)
            if (!s.nonClasse && keep(s)) s,
        ]..sort((a, b) {
          final c = _compare(a, b);
          return c != 0 ? c : served(a, b);
        });
    final unranked =
        [
          for (final s in page.eleves)
            if (s.nonClasse && keep(s)) s,
        ]..sort((a, b) {
          final c = a.identite.fullName.compareTo(b.identite.fullName);
          return c != 0 ? c : served(a, b);
        });
    return [...ranked, ...unranked];
  }

  int _compare(ClassResultsStudent a, ClassResultsStudent b) {
    int byPlace() => (a.place ?? 1 << 30).compareTo(b.place ?? 1 << 30);
    final int result;
    switch (sort.key) {
      case ClassResultsSort.place:
        result = byPlace();
      case ClassResultsSort.name:
        result = a.identite.fullName.compareTo(b.identite.fullName);
      default:
        final va = sort.key == ClassResultsSortKeys.average
            ? a.pourcentage
            : a.colonnes[sort.key];
        final vb = sort.key == ClassResultsSortKeys.average
            ? b.pourcentage
            : b.colonnes[sort.key];
        // Une case vide va en fin, quel que soit le sens.
        if (va == null || vb == null) {
          if (va == vb) return byPlace();
          return va == null ? 1 : -1;
        }
        result = va.compareTo(vb);
    }
    final ordered = sort.descending ? -result : result;
    return ordered != 0 ? ordered : byPlace();
  }

  /// La tranche choisie, en bornes [min, max) — prises du serveur.
  (double, double)? _range(List<ResultsBucket> buckets) {
    if (bucket == null) return null;
    for (final b in buckets) {
      if (b.tranche == bucket) {
        // La dernière tranche inclut 100.
        return (b.min, b.max >= 100 ? 100.01 : b.max);
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [tab, outcome, gender, bucket, query, sort];
}

abstract final class ClassResultsSortKeys {
  static const average = '#average';
}
