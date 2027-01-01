import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_heat_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que disent les couleurs : la barre du mois, ou les cases de l'année.
class FicheLegend extends StatelessWidget {
  final bool yearly;

  const FicheLegend({super.key, required this.yearly});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = yearly
        ? [
            for (final band in HrPresenceBand.values)
              (
                FicheHeatCell.colorsOf(band).$1,
                switch (band) {
                  HrPresenceBand.high => l10n.hrPresFileHeatHigh,
                  HrPresenceBand.good => l10n.hrPresFileHeatGood,
                  HrPresenceBand.fair => l10n.hrPresFileHeatFair,
                  HrPresenceBand.low => l10n.hrPresFileHeatLow,
                },
              ),
          ]
        : [
            (AppColors.presenceMarkPresent, l10n.hrPresFileLegendPresence),
            (AppColors.presenceMarkLate, l10n.hrPresFileLegendLateBar),
            (AppColors.presenceMarkAbsent, l10n.hrPresFileLegendAbsence),
          ];
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.xs,
        children: [
          for (final (color, label) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppDimensions.hrPresFileLegendDot,
                  height: AppDimensions.hrPresFileLegendDot,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppSpacing.xs - 1),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.tight),
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
