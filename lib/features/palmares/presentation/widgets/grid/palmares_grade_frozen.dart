import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/grid/palmares_grid_hover.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mesures de la grille, au texte de l'appareil : au téléphone
/// (carte < 520), Place 46 et Élève 118 (spec §4.1).
class PalmaresGradeGeometry {
  final double scale;
  final bool compact;
  final double placeW;
  final double studentW;
  final double partH;
  final double headH;
  final double rowH;
  final double footH;
  final double unrankedH;

  const PalmaresGradeGeometry._({
    required this.scale,
    required this.compact,
    required this.placeW,
    required this.studentW,
    required this.partH,
    required this.headH,
    required this.rowH,
    required this.footH,
    required this.unrankedH,
  });

  factory PalmaresGradeGeometry.of(BuildContext context, double width) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final compact = width < AppBreakpoints.palmaresGridCompactMax;
    return PalmaresGradeGeometry._(
      scale: scale,
      compact: compact,
      placeW:
          (compact
              ? AppDimensions.rplGridPlacePhone
              : AppDimensions.palmaresGridPlace) *
          scale,
      studentW:
          (compact
              ? AppDimensions.rplGridStudentPhone
              : AppDimensions.palmaresGridStudent) *
          scale,
      partH: AppDimensions.rplGridPartHeader * scale,
      headH: AppDimensions.rplGridHeader * scale,
      rowH: AppDimensions.palmaresGridRow * scale,
      footH: AppDimensions.rplGridFooter * scale,
      unrankedH: AppDimensions.rpvUnrankedRow * scale,
    );
  }
}

const _headPadding = EdgeInsets.only(
  left: AppSpacing.md,
  right: AppSpacing.xs,
  bottom: AppSpacing.sm,
);

/// Au téléphone, la colonne Place (46) garde « Place » et « NC » entiers.
const _headPaddingTight = EdgeInsets.only(
  left: AppSpacing.xs,
  right: AppSpacing.xs,
  bottom: AppSpacing.sm,
);

/// Place et Élève, figés pendant que les branches défilent.
class PalmaresGradeFrozen extends StatelessWidget {
  final List<PalmaresEleve> rows;
  final PalmaresGradeGeometry geometry;

  /// Rejoue la cascade des lignes (le tri change), comme la partie qui
  /// défile.
  final Object? replayKey;

  const PalmaresGradeFrozen({
    super.key,
    required this.rows,
    required this.geometry,
    this.replayKey,
  });

  /// Le fond d'une ligne : blanc, gris clair pour un non classé, éclairé
  /// au survol.
  static Color _colorOf(PalmaresEleve e, bool hovered, int i) => e.nonClasse
      ? AppColors.rpvUnrankedWash
      : hovered
      ? AppColors.rtbHoverWash
      : i.isOdd
      ? AppColors.rpvRowWash
      : AppColors.surfaceRaised;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final g = geometry;
    return Column(
      children: [
        PalmaresGridBox(
          width: g.placeW + g.studentW,
          height: g.partH,
          color: PalmaresGridBox.headerSurface,
          child: const SizedBox.shrink(),
        ),
        Row(
          children: [
            PalmaresGridBox(
              width: g.placeW,
              divider: false,
              height: g.headH,
              color: PalmaresGridBox.headerSurface,
              bottom: PalmaresGridBox.headerRule,
              alignment: Alignment.bottomLeft,
              padding: g.compact ? _headPaddingTight : _headPadding,
              child: PalmaresHeaderLabel(
                l10n.palmaresGridPlace,
                align: TextAlign.start,
              ),
            ),
            PalmaresGridBox(
              width: g.studentW,
              height: g.headH,
              color: PalmaresGridBox.headerSurface,
              bottom: PalmaresGridBox.headerRule,
              alignment: Alignment.bottomLeft,
              padding: _headPadding,
              child: PalmaresHeaderLabel(
                l10n.palmaresColStudent,
                align: TextAlign.start,
              ),
            ),
          ],
        ),
        for (final (i, eleve) in rows.indexed)
          PalmaresGridRowFrame(
            studentId: eleve.studentId,
            index: i,
            replayKey: replayKey,
            builder: (hovered) => Row(
              children: [
                PalmaresGridBox(
                  width: g.placeW,
                  divider: false,
                  height: eleve.nonClasse ? g.unrankedH : g.rowH,
                  color: _colorOf(eleve, hovered, i),
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(
                    horizontal: g.compact ? AppSpacing.xs : AppSpacing.md,
                  ),
                  child: PalmaresPlaceBadge(eleve: eleve),
                ),
                PalmaresGridBox(
                  width: g.studentW,
                  height: eleve.nonClasse ? g.unrankedH : g.rowH,
                  color: _colorOf(eleve, hovered, i),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(
                    left: AppSpacing.md,
                    right: AppSpacing.xs,
                  ),
                  child: PalmaresStudentCell(eleve: eleve, showSex: !g.compact),
                ),
              ],
            ),
          ),
        PalmaresGridBox(
          width: g.placeW + g.studentW,
          height: g.footH,
          color: AppColors.rpvFootWash,
          top: PalmaresGridBox.headerRule,
          bottom: BorderSide.none,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.xs,
            // La place de la barre de défilement, sous les chiffres.
            bottom: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.rplGridClassAverage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.finance.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.rplGridAverageSub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
