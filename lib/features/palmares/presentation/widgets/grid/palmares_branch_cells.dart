import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_hover.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _figures = [FontFeature.tabularFigures()];

/// Le pied d'une branche : la moyenne de la classe, et combien sont sous
/// la moitié.
class PalmaresBranchFooter extends StatelessWidget {
  final PalmaresBranche branche;
  final PalmaresCellMode mode;

  const PalmaresBranchFooter({
    super.key,
    required this.branche,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = mode == PalmaresCellMode.notes
        ? PalmaresFormat.score(branche.moyennePoints)
        : branche.moyenneClasse == null
        ? PalmaresFormat.dash
        : l10n.palmaresPercentValue(PalmaresFormat.unit(branche.moyenneClasse));
    final below = branche.sousLaMoitie;
    final pct = branche.moyenneClasse;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          mode == PalmaresCellMode.both
              ? PalmaresFormat.score(branche.moyennePoints)
              : average,
          maxLines: 1,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
            height: 1.2,
            fontFeatures: _figures,
          ),
        ),
        if (mode == PalmaresCellMode.both && pct != null)
          Text(
            l10n.palmaresPercentValue(PalmaresFormat.unit(pct)),
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
              height: 1.2,
              fontFeatures: _figures,
            ),
          ),
        if (below != null)
          Text(
            below == 0 ? l10n.rplGridNoneBelow : l10n.rplGridBelow(below),
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(
              color: below == 0 ? AppColors.textMuted : AppColors.rpvRedInk,
              height: 1.2,
            ),
          ),
      ],
    );
  }
}

/// L'en-tête d'une branche : son nom entier et son maximum ; la toucher classe
/// la grille par elle, la retoucher revient au classement.
class PalmaresBranchHeader extends StatelessWidget {
  final PalmaresBranche branch;
  final bool sorted;
  final double width;
  final double height;
  final ValueChanged<String> onSort;

  const PalmaresBranchHeader({
    super.key,
    required this.branch,
    required this.sorted,
    required this.width,
    required this.height,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final b = branch;
    return PalmaresGridColumnRegion(
      ligneId: b.ligneId,
      child: Tooltip(
        message: b.libelle,
        child: Semantics(
          button: true,
          selected: sorted,
          label: l10n.palmaresGridSortAction(b.libelleCourt),
          excludeSemantics: true,
          child: Material(
            color: sorted
                ? AppColors.bleuArdoiseSoft
                : PalmaresGridBox.headerSurface,
            child: InkWell(
              onTap: () => onSort(b.ligneId),
              child: PalmaresGridBox(
                width: width,
                height: height,
                bottom: PalmaresGridBox.headerRule,
                padding: const EdgeInsets.only(
                  left: AppDimensions.spacingXS,
                  right: AppDimensions.spacingXS,
                  bottom: AppDimensions.spacingS,
                ),
                alignment: Alignment.bottomCenter,
                child: PalmaresHeaderLabel(
                  b.libelle,
                  sub: l10n.palmaresGridMax(PalmaresFormat.score(b.max)),
                  sorted: sorted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
