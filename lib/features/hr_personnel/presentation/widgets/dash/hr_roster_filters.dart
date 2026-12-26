import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Rechercher, choisir une catégorie, ordonner — puis, en puces, ce qu'un
/// panneau a posé et qu'aucun champ ne montre.
class HrRosterFilters extends StatelessWidget {
  final HrRosterQuery query;
  final HrStaffStats stats;
  final ValueChanged<String> onText;
  final HrDashAsk onAsk;

  const HrRosterFilters({
    super.key,
    required this.query,
    required this.stats,
    required this.onText,
    required this.onAsk,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final search = DebouncedSearchField(
      label: l10n.hrRosterSearchLabel,
      hint: l10n.hrRosterSearchPlaceholder,
      query: query.text,
      // Le cubit attend la fin de la frappe : l'écran sait tout de suite que
      // la liste affichée n'est plus la bonne, et n'imprime pas l'ancienne.
      delay: Duration.zero,
      hideLabel: true,
      onChanged: onText,
    );
    final category = HrSegments<HrCategoryKey?>(
      semanticsLabel: l10n.hrCategoryFilterLabel,
      selected: query.category,
      onSelected: (key) => onAsk(query.withCategory(key)),
      options: [
        (value: null, label: l10n.hrDashAll, dot: null, count: stats.headcount),
        // Une catégorie choisie reste offerte même vidée entre-temps. Jamais
        // « non renseignée » : le serveur la refuserait.
        for (final key in HrCategoryKey.values)
          if (key != HrCategoryKey.unknown &&
              (stats.countOf(key) > 0 || key == query.category))
            (
              value: key,
              label: HrPersonnelLabels.category(l10n, key),
              dot: HrPersonnelLabels.categoryColor(key),
              count: stats.countOf(key),
            ),
      ],
    );
    final sort = HrSegments<HrRosterSort>(
      semanticsLabel: l10n.hrDashSortA11y,
      selected: query.sort,
      onSelected: (value) => onAsk(query.withSort(value)),
      options: [
        for (final (value, label) in [
          (HrRosterSort.name, l10n.hrDashSortName),
          (HrRosterSort.oldest, l10n.hrDashSortOldest),
          (HrRosterSort.newest, l10n.hrDashSortNewest),
        ])
          (value: value, label: label, dot: null, count: null),
      ],
    );
    final chips = _chips(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) =>
              box.maxWidth >= AppBreakpoints.sideBySideMin
              ? Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(child: search),
                    // La recherche garde sa part : au-delà, les choix passent
                    // à la ligne plutôt que de l'écraser.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            box.maxWidth -
                            AppDimensions.hrFileSearchMin -
                            AppSpacing.sm,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [category, sort],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [search, category, sort],
                ),
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: chips,
          ),
        ],
      ],
    );
  }

  List<Widget> _chips(AppLocalizations l10n) => [
    if (query.seniority case final band?)
      ResultsFilterChip(
        label: HrPersonnelLabels.band(l10n, band),
        clearLabel: l10n.hrDashClearChip,
        onClear: () => onAsk(query.withSeniority(null)),
      ),
    if (query.incompleteOnly)
      ResultsFilterChip(
        label: l10n.hrDashIncompleteChip,
        clearLabel: l10n.hrDashClearChip,
        onClear: () => onAsk(query.withIncompleteOnly(value: false)),
      ),
    if (query.isFiltering)
      TextButton.icon(
        onPressed: () => onAsk(query.cleared()),
        icon: const Icon(Icons.filter_alt_off_outlined),
        label: Text(l10n.hrDashClearFilters),
      ),
  ];
}
