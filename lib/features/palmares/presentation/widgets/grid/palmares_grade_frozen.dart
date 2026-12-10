import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_grid_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mesures de la grille, au texte de l'appareil : au téléphone
/// (< 700), Place 46 et Élève 118 (spec §4.1).
class PalmaresGradeGeometry {
  final double scale;
  final bool compact;
  final double placeW;
  final double studentW;
  final double partH;
  final double headH;
  final double rowH;
  final double footH;

  const PalmaresGradeGeometry._({
    required this.scale,
    required this.compact,
    required this.placeW,
    required this.studentW,
    required this.partH,
    required this.headH,
    required this.rowH,
    required this.footH,
  });

  factory PalmaresGradeGeometry.of(BuildContext context, double width) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final compact = width < AppBreakpoints.palmaresCompactMax;
    return PalmaresGradeGeometry._(
      scale: scale,
      compact: compact,
      placeW:
          (compact
              ? AppDimensions.rplGridPlacePhone
              : AppDimensions.palmaresGridPlace) *
          scale,
      studentW: compact
          ? AppDimensions.rplGridStudentPhone * scale
          : AppDimensions.palmaresGridStudent,
      partH: AppDimensions.rplGridPartHeader * scale,
      headH: AppDimensions.palmaresGridHeader * scale,
      rowH: AppDimensions.palmaresGridRow * scale,
      footH: AppDimensions.rplGridFooter * scale,
    );
  }
}

/// Place et Élève, figés pendant que les branches défilent.
class PalmaresGradeFrozen extends StatelessWidget {
  final List<PalmaresEleve> rows;
  final PalmaresGradeGeometry geometry;
  final Color Function(int index) zebra;

  const PalmaresGradeFrozen({
    super.key,
    required this.rows,
    required this.geometry,
    required this.zebra,
  });

  static Color zebraOf(int i) =>
      i.isOdd ? ListingTones.table.zebra : AppColors.surfaceRaised;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final g = geometry;
    return Column(
      children: [
        PalmaresGridBox(
          width: g.placeW + g.studentW,
          height: g.partH,
          color: ListingTones.table.header,
          child: const SizedBox.shrink(),
        ),
        Row(
          children: [
            PalmaresGridBox(
              width: g.placeW,
              height: g.headH,
              color: ListingTones.table.header,
              child: PalmaresHeaderLabel(l10n.palmaresGridPlace),
            ),
            PalmaresGridBox(
              width: g.studentW,
              height: g.headH,
              color: ListingTones.table.header,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: PalmaresHeaderLabel(l10n.palmaresColStudent),
            ),
          ],
        ),
        for (final (i, eleve) in rows.indexed)
          Row(
            children: [
              PalmaresGridBox(
                width: g.placeW,
                height: g.rowH,
                color: zebra(i),
                child: PalmaresPlaceBadge(eleve: eleve),
              ),
              PalmaresGridBox(
                width: g.studentW,
                height: g.rowH,
                color: zebra(i),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: PalmaresStudentCell(eleve: eleve, showSex: !g.compact),
              ),
            ],
          ),
        PalmaresGridBox(
          width: g.placeW + g.studentW,
          height: g.footH,
          color: AppColors.bleuArdoiseSoft,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            l10n.rplGridClassAverage,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
