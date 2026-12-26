import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Chercher, choisir une catégorie, passer des cartes à la liste. En puces, ce
/// qu'une tuile ou la pastille du réseau a posé et qu'aucun champ ne montre.
class HrFileToolbar extends StatelessWidget {
  final HrRosterQuery query;
  final CollectionViewMode viewMode;

  /// Des agents de catégorie non renseignée existent : la proposer aussi.
  final bool hasUnknownCategory;
  final ValueChanged<String> onText;
  final ValueChanged<HrCategoryKey?> onCategory;
  final ValueChanged<CollectionViewMode> onViewMode;
  final VoidCallback onClearIncomplete;
  final VoidCallback onClearUnsent;
  final VoidCallback onClearAll;

  const HrFileToolbar({
    super.key,
    required this.query,
    required this.viewMode,
    required this.hasUnknownCategory,
    required this.onText,
    required this.onCategory,
    required this.onViewMode,
    required this.onClearIncomplete,
    required this.onClearUnsent,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final search = DebouncedSearchField(
      label: l10n.staffSearchLabel,
      hint: l10n.staffSearchPlaceholder,
      query: query.text,
      onChanged: onText,
      hideLabel: true,
      clearLabel: l10n.selectSearchClear,
    );
    final clear = query.isFiltering ? _clear(l10n) : null;
    final chips = _chips(l10n);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rtbPanelShadow,
            blurRadius: AppDimensions.motionLiftBlur,
            offset: Offset(0, AppDimensions.motionLiftShadowY),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= AppBreakpoints.sideBySideMin;
            final category = _category(l10n, icons: HrWindow.isNarrow(context));
            final mode = _mode(l10n);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                if (wide)
                  Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(child: search),
                      // La recherche garde sa part : au-delà, les choix
                      // passent à la ligne plutôt que de l'écraser.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth:
                              box.maxWidth -
                              AppDimensions.hrFileSearchMin -
                              AppSpacing.md,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [category, mode, ?clear],
                        ),
                      ),
                    ],
                  )
                else ...[
                  search,
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [category, mode, ?clear],
                  ),
                ],
                if (chips.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: chips,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _category(AppLocalizations l10n, {required bool icons}) =>
      HrSegments<HrCategoryKey?>(
        semanticsLabel: l10n.hrCategoryFilterLabel,
        selected: query.category,
        onSelected: onCategory,
        iconOf: icons
            ? (key) => key == null ? null : HrPersonnelLabels.categoryIcon(key)
            : null,
        options: [
          (value: null, label: l10n.hrFileCategoryAll, dot: null, count: null),
          for (final key in HrCategoryKey.values)
            if (key != HrCategoryKey.unknown ||
                hasUnknownCategory ||
                query.category == key)
              (
                value: key,
                label: HrPersonnelLabels.category(l10n, key),
                dot: HrPersonnelLabels.categoryColor(key),
                count: null,
              ),
        ],
      );

  Widget _mode(AppLocalizations l10n) => HrSegments<CollectionViewMode>(
    semanticsLabel: l10n.collectionViewLabel,
    selected: viewMode,
    onSelected: onViewMode,
    options: [
      (
        value: CollectionViewMode.grid,
        label: l10n.collectionViewGrid,
        dot: null,
        count: null,
      ),
      (
        value: CollectionViewMode.list,
        label: l10n.collectionViewList,
        dot: null,
        count: null,
      ),
    ],
  );

  Widget _clear(AppLocalizations l10n) => OutlinedButton.icon(
    onPressed: onClearAll,
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.financeInk,
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: const StadiumBorder(),
      side: const BorderSide(color: AppColors.border),
      textStyle: AppTypography.calendarRowTitleSmall,
    ),
    icon: const Icon(Icons.close, size: AppDimensions.detailMiniIconSize),
    label: Text(l10n.hrDashClearFilters),
  );

  List<Widget> _chips(AppLocalizations l10n) => [
    if (query.incompleteOnly)
      ResultsFilterChip(
        label: l10n.hrDashIncompleteChip,
        clearLabel: l10n.hrDashClearChip,
        onClear: onClearIncomplete,
      ),
    if (query.unsentOnly)
      ResultsFilterChip(
        label: l10n.hrFilePendingChip,
        clearLabel: l10n.hrDashClearChip,
        onClear: onClearUnsent,
      ),
  ];
}
