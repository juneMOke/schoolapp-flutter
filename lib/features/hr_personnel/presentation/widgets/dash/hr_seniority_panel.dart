import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_bar_rows.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ancienneté » : une barre par tranche non vide ; une ligne ouvre la liste
/// de ses agents. Ceux qui n'ont pas de date d'entrée sont dits à part.
class HrSeniorityPanel extends StatelessWidget {
  final HrStaffStats stats;
  final ValueChanged<HrSeniorityBand> onBand;

  const HrSeniorityPanel({
    super.key,
    required this.stats,
    required this.onBand,
  });

  static Color colorOf(HrSeniorityBand band) => switch (band) {
    HrSeniorityBand.underTwo => AppColors.orDoux,
    HrSeniorityBand.twoToFive => AppColors.hrCategoryAdministrative,
    HrSeniorityBand.sixToTen => AppColors.bleuArdoise,
    HrSeniorityBand.overTen => AppColors.bleuProfond,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Au texte agrandi, un téléphone n'a pas la place de « Moins de 2 ans ».
    final brief =
        MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax &&
        MediaQuery.textScalerOf(context).scale(1) > 1;
    final undated = stats.seniorityUnknown;
    return ResultsPanel(
      icon: Icons.schedule_rounded,
      tone: AppColors.hrCategoryAdministrative,
      toneSoft: AppColors.hrSenioritySoft,
      title: l10n.hrDashSeniorityTitle,
      subtitle: l10n.hrDashSeniorityHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloBarRows(
            scale: EteeloBarRowsScale.byMax,
            alignBars: true,
            barHeight: AppDimensions.hrDashBarHeight,
            labelStyle: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            rows: [
              for (final band in HrSeniorityBand.values)
                if (stats.seniorityBands[band] case final count? when count > 0)
                  EteeloBarRow(
                    label: brief
                        ? HrPersonnelLabels.bandShort(l10n, band)
                        : HrPersonnelLabels.band(l10n, band),
                    // La voix dit la tranche en entier, jamais « < 2 ans ».
                    semanticsLabel: [
                      HrPersonnelLabels.band(l10n, band),
                      l10n.hrDashShare(
                        HrPersonnelLabels.percent(count, stats.headcount),
                      ),
                      l10n.hrAgentsCount(count),
                    ].join(', '),
                    value: count,
                    valueLabel: l10n.hrAgentsCount(count),
                    caption: l10n.hrDashShare(
                      HrPersonnelLabels.percent(count, stats.headcount),
                    ),
                    color: colorOf(band),
                    onTap: () => onBand(band),
                  ),
            ],
          ),
          if (undated > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                l10n.hrDashSeniorityUndated(undated),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
