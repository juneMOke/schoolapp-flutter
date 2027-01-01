import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_hover.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';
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
    final ink = below ? AppColors.rpvRedInk : AppColors.textPrimary;
    final pct = cell.pourcentage == null
        ? PalmaresFormat.dash
        : l10n.palmaresPercentValue(PalmaresFormat.unit(cell.pourcentage));
    final both = mode == PalmaresCellMode.both;
    final dot = Semantics(
      label: l10n.rplGridBestNote,
      child: Container(
        margin: const EdgeInsets.only(right: AppDimensions.spacingXS),
        width: AppDimensions.rplGoldDot,
        height: AppDimensions.rplGoldDot,
        decoration: const BoxDecoration(
          color: AppColors.orDoux,
          shape: BoxShape.circle,
        ),
      ),
    );
    final main = mode == PalmaresCellMode.percents
        ? pct
        : noteOf(cell, headerMax);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cell.meilleure) dot,
            Flexible(
              child: Text(
                main,
                maxLines: 1,
                style: AppTypography.labelLarge.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                  fontFeatures: _figures,
                ),
              ),
            ),
          ],
        ),
        if (both)
          Text(
            pct,
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(
              color: below ? ink : AppColors.textMuted,
              fontFeatures: _figures,
            ),
          ),
      ],
    );
  }
}

/// Une case de note dans sa boîte : rosée sous la moitié, teintée quand sa
/// branche classe la grille, éclairée quand on survole sa ligne ou sa
/// colonne (spec §4.10).
class PalmaresGradeBox extends StatelessWidget {
  final PalmaresCase cell;
  final PalmaresBranche branch;
  final PalmaresCellMode mode;
  final bool sorted;
  final bool rowHovered;

  /// Une ligne sur deux, à peine teintée.
  final bool stripe;
  final double width;
  final double height;

  const PalmaresGradeBox({
    super.key,
    required this.cell,
    required this.branch,
    required this.mode,
    required this.sorted,
    required this.width,
    required this.height,
    this.rowHovered = false,
    this.stripe = false,
  });

  @override
  Widget build(BuildContext context) {
    final lit =
        rowHovered ||
        PalmaresGridHoverScope.of(context)?.column == branch.ligneId;
    return PalmaresGridColumnRegion(
      ligneId: branch.ligneId,
      child: AnimatedContainer(
        duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
        width: width,
        height: height,
        color: cell.counted && PalmaresGradeCell.isBelow(cell)
            ? AppColors.rpvCellBelow
            : sorted
            ? AppColors.bleuArdoiseSoft
            : lit
            ? AppColors.rtbHoverWash
            : stripe
            ? AppColors.rpvRowWash
            : AppColors.surfaceRaised,
        child: PalmaresGridBox(
          width: width,
          height: height,
          child: PalmaresGradeCell(
            cell: cell,
            headerMax: branch.max,
            mode: mode,
          ),
        ),
      ),
    );
  }
}
