import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_name_order.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';

/// L'ordre d'une liste du personnel.
enum HrRosterSort {
  /// Alphabétique : nom, post-nom, prénom.
  name,

  /// Alphabétique inversé — l'en-tête « Agent » du Fichier, touché une fois.
  nameDescending,

  /// Les plus anciens d'abord (date d'entrée croissante).
  oldest,

  /// Les plus récents d'abord (date d'entrée décroissante).
  newest,
}

/// Les critères d'une liste du personnel : recherche, catégorie, ordre. Tout
/// se recalcule en mémoire, sans jamais relire la base.
class HrRosterQuery extends Equatable {
  final String text;

  /// `null` = toutes les catégories.
  final HrCategoryKey? category;

  /// `null` = toutes les tranches. Un agent sans date d'entrée n'est dans
  /// aucune.
  final HrSeniorityBand? seniority;

  /// Les dossiers incomplets seulement.
  final bool incompleteOnly;

  /// Le contrat en vigueur ; `null` = tous. Le Fichier seul le propose.
  final StaffContractFilter? contract;

  /// Les agents dont quelque chose attend sur la tablette (fiche, contrat ou
  /// pièce, refus compris). Le Fichier seul le propose.
  final bool unsentOnly;
  final HrRosterSort sort;

  const HrRosterQuery({
    this.text = '',
    this.category,
    this.seniority,
    this.incompleteOnly = false,
    this.contract,
    this.unsentOnly = false,
    this.sort = HrRosterSort.name,
  });

  static const HrRosterQuery none = HrRosterQuery();

  bool get hasText => text.trim().isNotEmpty;

  /// Un filtre réduit-il la liste ? L'ordre, lui, ne retire personne.
  bool get isFiltering =>
      hasText ||
      category != null ||
      seniority != null ||
      incompleteOnly ||
      contract != null ||
      unsentOnly;

  HrRosterQuery _copy({
    String? text,
    HrCategoryKey? Function()? category,
    HrSeniorityBand? Function()? seniority,
    bool? incompleteOnly,
    StaffContractFilter? Function()? contract,
    bool? unsentOnly,
    HrRosterSort? sort,
  }) => HrRosterQuery(
    text: text ?? this.text,
    category: category == null ? this.category : category(),
    seniority: seniority == null ? this.seniority : seniority(),
    incompleteOnly: incompleteOnly ?? this.incompleteOnly,
    contract: contract == null ? this.contract : contract(),
    unsentOnly: unsentOnly ?? this.unsentOnly,
    sort: sort ?? this.sort,
  );

  HrRosterQuery withText(String value) => _copy(text: value);

  HrRosterQuery withCategory(HrCategoryKey? value) =>
      _copy(category: () => value);

  /// Un second tap sur la catégorie active la retire.
  HrRosterQuery toggleCategory(HrCategoryKey value) =>
      withCategory(value == category ? null : value);

  HrRosterQuery withSeniority(HrSeniorityBand? value) =>
      _copy(seniority: () => value);

  /// Un second tap sur la tranche active la retire.
  HrRosterQuery toggleSeniority(HrSeniorityBand value) =>
      withSeniority(value == seniority ? null : value);

  HrRosterQuery withIncompleteOnly({required bool value}) =>
      _copy(incompleteOnly: value);

  HrRosterQuery withContract(StaffContractFilter? value) =>
      _copy(contract: () => value);

  HrRosterQuery withUnsentOnly({required bool value}) =>
      _copy(unsentOnly: value);

  HrRosterQuery withSort(HrRosterSort value) => _copy(sort: value);

  /// Vide tous les filtres ; garde l'ordre choisi.
  HrRosterQuery cleared() => HrRosterQuery(sort: sort);

  bool accepts(StaffFileRow row, {required String today}) {
    if (category != null && HrCategoryKey.of(row.member.category) != category) {
      return false;
    }
    if (seniority != null &&
        HrSeniorityBand.of(HrSeniority.yearsAt(row.member.entryDate, today)) !=
            seniority) {
      return false;
    }
    if (incompleteOnly && !row.isIncomplete) return false;
    if (contract != null && !contract!.matches(row.kind)) return false;
    if (unsentOnly && row.sync == RecordSyncState.synced) return false;
    return StaffMemberSearch.matches(row.member, text);
  }

  /// Les lignes de [rows] qui passent les filtres, dans l'ordre demandé.
  /// [today] : le jour où l'ancienneté se compte.
  List<StaffFileRow> apply(
    Iterable<StaffFileRow> rows, {
    required String today,
  }) => [
    for (final row in rows)
      if (accepts(row, today: today)) row,
  ]..sort(_compare);

  int _compare(StaffFileRow a, StaffFileRow b) => switch (sort) {
    HrRosterSort.name => HrNameOrder.compare(a.member, b.member),
    HrRosterSort.nameDescending => HrNameOrder.compare(b.member, a.member),
    HrRosterSort.oldest => _byEntry(a, b, ascending: true),
    HrRosterSort.newest => _byEntry(a, b, ascending: false),
  };

  /// Par date d'entrée ; une date absente ou illisible va **en fin de liste**
  /// dans les deux sens — elle ne dit ni « ancien » ni « récent ». À date
  /// égale, l'ordre alphabétique.
  static int _byEntry(
    StaffFileRow a,
    StaffFileRow b, {
    required bool ascending,
  }) {
    final left = HrSeniority.entryOf(a.member.entryDate);
    final right = HrSeniority.entryOf(b.member.entryDate);
    if (left != right) {
      if (left == null) return 1;
      if (right == null) return -1;
      final order = left.compareTo(right);
      return ascending ? order : -order;
    }
    return HrNameOrder.compare(a.member, b.member);
  }

  @override
  List<Object?> get props => [
    text,
    category,
    seniority,
    incompleteOnly,
    contract,
    unsentOnly,
    sort,
  ];
}
