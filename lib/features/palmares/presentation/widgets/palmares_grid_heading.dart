import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titre de la grille, la consigne de tri, et ce que montrent les cases.
class PalmaresGridHeading extends StatelessWidget {
  final String? sortedName;
  final PalmaresCellMode mode;
  final ValueChanged<PalmaresCellMode> onMode;

  const PalmaresGridHeading({
    super.key,
    required this.sortedName,
    required this.mode,
    required this.onMode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: AppSpacing.cardPadding,
      child: LeadingTrailingRow(
        gap: AppSpacing.md,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.palmaresGridTitle,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              sortedName == null
                  ? l10n.palmaresGridSortHint
                  : l10n.palmaresGridSortedBy(sortedName!),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        trailing: Semantics(
          container: true,
          label: l10n.palmaresGridModeLabel,
          child: SegmentedTabFilter<PalmaresCellMode>(
            style: SegmentedTabFilterStyle.window,
            selected: mode,
            onSelected: onMode,
            options: [
              SegmentedTabOption(
                label: l10n.palmaresGridModeNotes,
                value: PalmaresCellMode.notes,
              ),
              SegmentedTabOption(
                label: l10n.palmaresGridModePercents,
                value: PalmaresCellMode.percents,
              ),
              SegmentedTabOption(
                label: l10n.palmaresGridModeBoth,
                value: PalmaresCellMode.both,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La légende des abrégés : « FRA : Français », pour qui n'a pas de survol.
class PalmaresCodesLegend extends StatelessWidget {
  final List<PalmaresBranche> branches;
  final Map<String, String> codes;

  const PalmaresCodesLegend({
    super.key,
    required this.branches,
    required this.codes,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        for (final b in branches)
          Text(
            l10n.palmaresGridCode(codes[b.ligneId] ?? '', b.libelleCourt),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}
