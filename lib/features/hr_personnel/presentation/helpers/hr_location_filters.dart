import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';

/// Ce que l'adresse demande — chaque champ déjà ramené à une valeur valide.
class HrLocationFilters {
  final HrCategoryKey? category;
  final HrSeniorityBand? seniority;
  final bool incompleteOnly;
  final HrRosterSort sort;
  final CollectionViewMode viewMode;

  /// L'onglet demandé, tel qu'écrit ; `null` : celui par défaut.
  final String? tab;

  const HrLocationFilters({
    required this.category,
    this.seniority,
    this.incompleteOnly = false,
    required this.sort,
    required this.viewMode,
    this.tab,
  });

  /// La question de l'adresse, la recherche en cours gardée.
  HrRosterQuery applyTo(HrRosterQuery query) => query
      .withCategory(category)
      .withSeniority(seniority)
      .withIncompleteOnly(value: incompleteOnly)
      .withSort(sort);
}
