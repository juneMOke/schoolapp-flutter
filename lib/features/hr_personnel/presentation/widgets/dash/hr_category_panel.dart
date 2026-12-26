import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_bar_rows.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par catégorie » : une barre par catégorie présente ; une ligne ouvre la
/// liste de ses agents.
class HrCategoryPanel extends StatelessWidget {
  final HrStaffStats stats;
  final ValueChanged<HrCategoryKey> onCategory;

  const HrCategoryPanel({
    super.key,
    required this.stats,
    required this.onCategory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.grid_view_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.hrDashCategoryTitle,
      subtitle: l10n.hrDashCategoryHint,
      child: EteeloBarRows(
        scale: EteeloBarRowsScale.byMax,
        alignBars: true,
        barHeight: AppDimensions.hrDashBarHeight,
        labelStyle: AppTypography.labelLarge.copyWith(
          color: AppColors.textPrimary,
        ),
        rows: [
          for (final category in stats.categories)
            EteeloBarRow(
              label: HrPersonnelLabels.category(l10n, category.key),
              value: category.count,
              valueLabel: l10n.hrAgentsCount(category.count),
              caption: l10n.hrDashShare(
                HrPersonnelLabels.percent(category.count, stats.headcount),
              ),
              color: HrPersonnelLabels.categoryColor(category.key),
              // Une catégorie que le serveur ne connaît pas ne se filtre pas.
              onTap: category.key == HrCategoryKey.unknown
                  ? null
                  : () => onCategory(category.key),
            ),
        ],
      ),
    );
  }
}
