import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_charts.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _figures = [FontFeature.tabularFigures()];

/// Une case de la grille v1 (P12) : la note sur **son** maximum — « 68 »
/// quand il est celui de l'en-tête, « 34 /40 » sinon —, son %, le point or
/// de la meilleure note de la branche ; rien de compté : « — ».
class PalmaresGradeCell extends StatelessWidget {
  final PalmaresCase cell;
  final double headerMax;
  final PalmaresCellMode mode;

  const PalmaresGradeCell({
    super.key,
    required this.cell,
    required this.headerMax,
    required this.mode,
  });

  /// La case est sous la moitié : rouge sur fond rosé.
  static bool isBelow(PalmaresCase cell) =>
      PalmaresTones.isBelow(cell.pourcentage);

  static String noteOf(PalmaresCase cell, double headerMax) {
    final total = PalmaresFormat.score(cell.total);
    final max = cell.max;
    if (cell.total == null || max == null || max == headerMax) return total;
    return '$total /${PalmaresFormat.score(max)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!cell.counted) {
      return Text(
        PalmaresFormat.dash,
        style: AppTypography.labelLarge.copyWith(color: AppColors.textMuted),
      );
    }
    final below = isBelow(cell);
    final ink = below ? PalmaresTones.belowInk : AppColors.textPrimary;
    final pct = cell.pourcentage == null
        ? PalmaresFormat.dash
        : l10n.palmaresPercentValue(cell.pourcentage!.round().toString());
    final both = mode == PalmaresCellMode.both;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mode != PalmaresCellMode.percents)
                Text(
                  noteOf(cell, headerMax),
                  maxLines: 1,
                  style: AppTypography.labelLarge.copyWith(
                    color: ink,
                    fontWeight: cell.meilleure ? FontWeight.w800 : null,
                    fontFeatures: _figures,
                  ),
                ),
              if (mode != PalmaresCellMode.notes)
                Text(
                  pct,
                  maxLines: 1,
                  style:
                      (both
                              ? AppTypography.labelSmall
                              : AppTypography.labelLarge)
                          .copyWith(
                            color: both && !below
                                ? AppColors.textSecondary
                                : ink,
                            fontFeatures: _figures,
                          ),
                ),
            ],
          ),
        ),
        if (cell.meilleure)
          Semantics(
            label: l10n.rplGridBestNote,
            child: Container(
              margin: const EdgeInsets.only(left: AppDimensions.spacingXS),
              width: AppDimensions.rplGoldDot,
              height: AppDimensions.rplGoldDot,
              decoration: const BoxDecoration(
                color: AppColors.orDoux,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

/// Le pied d'une branche : la moyenne de la classe (points ou %) et le
/// nombre d'élèves sous la moitié.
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
        : l10n.palmaresPercentValue(branche.moyenneClasse!.round().toString());
    final below = branche.sousLaMoitie;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          average,
          maxLines: 1,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
            fontFeatures: _figures,
          ),
        ),
        if (below != null)
          Text(
            below == 0 ? l10n.rplGridNoneBelow : l10n.rplGridBelow(below),
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(
              color: below == 0 ? AppColors.textMuted : PalmaresTones.belowInk,
            ),
          ),
      ],
    );
  }
}

/// L'en-tête d'une branche : son abrégé et son maximum ; la toucher classe
/// la grille par elle, la retoucher revient au classement.
class PalmaresBranchHeader extends StatelessWidget {
  final PalmaresBranche branch;
  final String? code;
  final bool sorted;
  final double width;
  final double height;
  final ValueChanged<String> onSort;

  const PalmaresBranchHeader({
    super.key,
    required this.branch,
    required this.code,
    required this.sorted,
    required this.width,
    required this.height,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final b = branch;
    return Tooltip(
      message: b.libelle,
      child: Semantics(
        button: true,
        selected: sorted,
        label: l10n.palmaresGridSortAction(b.libelleCourt),
        excludeSemantics: true,
        child: Material(
          color: sorted ? AppColors.bleuProfond : ListingTones.table.header,
          child: InkWell(
            onTap: () => onSort(b.ligneId),
            child: PalmaresGridBox(
              width: width,
              height: height,
              child: PalmaresHeaderLabel(
                code ?? b.libelleCourt,
                sub: l10n.palmaresGridMax(PalmaresFormat.score(b.max)),
                sorted: sorted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une case de note dans sa boîte : rosée sous la moitié, teintée quand sa
/// branche classe la grille.
class PalmaresGradeBox extends StatelessWidget {
  final PalmaresCase cell;
  final PalmaresBranche branch;
  final PalmaresCellMode mode;
  final bool sorted;
  final double width;
  final double height;
  final Color zebra;

  const PalmaresGradeBox({
    super.key,
    required this.cell,
    required this.branch,
    required this.mode,
    required this.sorted,
    required this.width,
    required this.height,
    required this.zebra,
  });

  @override
  Widget build(BuildContext context) => PalmaresGridBox(
    width: width,
    height: height,
    color: cell.counted && PalmaresGradeCell.isBelow(cell)
        ? PalmaresTones.belowSurface
        : sorted
        ? AppColors.bleuArdoiseSoft
        : zebra,
    child: PalmaresGradeCell(cell: cell, headerMax: branch.max, mode: mode),
  );
}
