import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_charts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que montrent les cases d'une branche.
enum PalmaresCellMode { notes, percents, both }

/// Une case de la grille : ses filets à droite et en bas, toujours. Les deux
/// côtés de la grille (figé, défilant) en sont faits, aux mêmes hauteurs.
class PalmaresGridBox extends StatelessWidget {
  final double width;
  final double height;
  final Color? color;
  final Alignment alignment;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const PalmaresGridBox({
    super.key,
    required this.width,
    required this.height,
    required this.child,
    this.color,
    this.alignment = Alignment.center,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
  });

  static final _rule = BorderSide(
    color: ListingTones.table.border,
    width: AppDimensions.palmaresGridRule,
  );

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: padding,
    alignment: alignment,
    decoration: BoxDecoration(
      color: color,
      border: Border(right: _rule, bottom: _rule),
    ),
    child: child,
  );
}

/// Un intitulé d'en-tête, sur la terre cuite des tables de résultats.
class PalmaresHeaderLabel extends StatelessWidget {
  final String text;
  final String? sub;
  final bool sorted;

  const PalmaresHeaderLabel(
    this.text, {
    super.key,
    this.sub,
    this.sorted = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = ListingTones.table;
    final ink = sorted ? tone.headerInkSorted : tone.headerInk;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelMedium.copyWith(
            color: ink,
            fontWeight: sorted ? FontWeight.w800 : FontWeight.w700,
            decoration: sorted ? TextDecoration.underline : null,
            decorationColor: ink,
          ),
        ),
        if (sub != null)
          Text(
            sub!,
            maxLines: 1,
            style: AppTypography.labelSmall.copyWith(color: ink),
          ),
      ],
    );
  }
}

/// La place, en pastille : les trois premiers en bleu profond.
class PalmaresPlaceBadge extends StatelessWidget {
  final PalmaresEleve eleve;

  const PalmaresPlaceBadge({super.key, required this.eleve});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = eleve.place;
    final ranked = !eleve.nonClasse && place != null;
    final podium = ranked && place <= 3;
    return Semantics(
      label: PalmaresFormat.place(l10n, eleve),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.palmaresGridBadgeWidth,
          minHeight: AppDimensions.palmaresGridBadgeHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: !ranked
              ? AppColors.border
              : podium
              ? AppColors.bleuProfond
              : AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brPill,
        ),
        child: Text(
          !ranked
              ? l10n.palmaresGridNotRankedShort
              : eleve.exAequo
              ? l10n.palmaresGridTiedShort(place)
              : '$place',
          style: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w800,
            color: !ranked
                ? AppColors.textSecondary
                : podium
                ? AppColors.blancCasse
                : AppColors.bleuProfond,
          ),
        ),
      ),
    );
  }
}

/// La note d'une branche et, selon [mode], son pourcentage des points.
class PalmaresScoreCell extends StatelessWidget {
  final double? value;
  final double max;
  final PalmaresCellMode mode;

  const PalmaresScoreCell({
    super.key,
    required this.value,
    required this.max,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = value == null || max <= 0 ? null : value! / max * 100;
    final below = PalmaresTones.isBelow(percent);
    final ink = value == null
        ? AppColors.textMuted
        : below
        ? PalmaresTones.belowInk
        : AppColors.textPrimary;
    const figures = [FontFeature.tabularFigures()];
    final pct = percent == null
        ? PalmaresFormat.dash
        : l10n.palmaresPercentValue(percent.round().toString());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mode != PalmaresCellMode.percents)
          Text(
            PalmaresFormat.score(value),
            maxLines: 1,
            style: AppTypography.labelLarge.copyWith(
              color: ink,
              fontFeatures: figures,
            ),
          ),
        if (mode != PalmaresCellMode.notes && value != null)
          Text(
            pct,
            maxLines: 1,
            style:
                (mode == PalmaresCellMode.both
                        ? AppTypography.labelSmall
                        : AppTypography.labelLarge)
                    .copyWith(
                      color: mode == PalmaresCellMode.both && !below
                          ? AppColors.textSecondary
                          : ink,
                      fontFeatures: figures,
                    ),
          ),
        if (mode == PalmaresCellMode.percents && value == null)
          Text(
            PalmaresFormat.dash,
            style: AppTypography.labelLarge.copyWith(color: ink),
          ),
      ],
    );
  }
}

/// L'élève : le nom en gras, le post-nom, le prénom et le sexe dessous.
class PalmaresStudentCell extends StatelessWidget {
  final PalmaresEleve eleve;

  /// Le sexe se tait au téléphone, où la colonne est resserrée.
  final bool showSex;

  const PalmaresStudentCell({
    super.key,
    required this.eleve,
    this.showSex = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rest = [
      eleve.postnom,
      eleve.prenom,
    ].where((p) => p != null && p.trim().isNotEmpty).join(' ');
    final sex = !showSex
        ? null
        : switch (eleve.genre) {
            ClassroomMemberGender.male => l10n.palmaresSexMale,
            ClassroomMemberGender.female => l10n.palmaresSexFemale,
            _ => null,
          };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eleve.nom,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelLarge.copyWith(
            color: eleve.nonClasse
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
        ),
        Text(
          [rest, ?sex].where((p) => p.isNotEmpty).join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
