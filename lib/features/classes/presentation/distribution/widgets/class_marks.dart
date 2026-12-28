import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_split_bar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le sexe d'un élève : une pastille teintée, son nom au lecteur d'écran.
class GenderMark extends StatelessWidget {
  final ClassGender gender;
  final double size;

  const GenderMark(
    this.gender, {
    super.key,
    this.size = AppDimensions.clsRepGender,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.clsRepGender(gender),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: gender.soft,
        borderRadius: AppRadius.brSm,
      ),
      child: Icon(gender.icon, size: size * _glyph, color: gender.color),
    ),
  );

  static const _glyph = 0.64;
}

/// La lettre d'une classe sur un carré à la couleur du cycle ; [icon] la
/// remplace quand la classe est seule.
class ClassLetter extends StatelessWidget {
  final String letter;
  final Color color;
  final IconData? icon;
  final double size;

  const ClassLetter({
    super.key,
    required this.letter,
    required this.color,
    this.icon,
    this.size = AppDimensions.clsRepLetter,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: size < AppDimensions.clsRepLetter
            ? AppRadius.brSm
            : AppRadius.brMd,
      ),
      child: icon == null
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                letter,
                style:
                    (size < AppDimensions.clsRepLetter
                            ? AppTypography.labelMedium
                            : AppTypography.titleMedium)
                        .copyWith(
                          color: AppColors.textOnDark,
                          fontWeight: FontWeight.w700,
                        ),
              ),
            )
          : Icon(icon, size: AppSpacing.lg, color: AppColors.textOnDark),
    ),
  );
}

/// Filles et garçons d'une classe, en une barre.
class ClassSplitBar extends StatelessWidget {
  final ClassLoad load;
  final double height;

  const ClassSplitBar(
    this.load, {
    super.key,
    this.height = AppDimensions.clsRepBar,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloSplitBar(
      height: height,
      showLegend: false,
      semanticsLabel: l10n.clsRepSplit(load),
      segments: [
        for (final gender in ClassGender.values)
          if (load.of(gender) > 0)
            EteeloSplitBarSegment(
              label: l10n.clsRepGender(gender),
              valueLabel: '${load.of(gender)}',
              value: load.of(gender),
              color: gender.color,
            ),
      ],
    );
  }
}

/// Où en est un niveau, en deux mots.
class LevelStatusPill extends StatelessWidget {
  final BoardLevel level;

  const LevelStatusPill(this.level, {super.key});

  @override
  Widget build(BuildContext context) {
    final tone = LevelStatusTone.of(
      level.distribution == LevelDistribution.single && level.needsWork
          ? LevelDistribution.newcomers
          : level.distribution,
    );
    return TonedPill(
      text: AppLocalizations.of(context)!.clsRepStatus(level),
      icon: tone.icon,
      ink: tone.ink,
      fill: tone.fill,
    );
  }
}

/// Une petite étiquette teintée.
class TonedPill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color ink;
  final Color fill;

  const TonedPill({
    super.key,
    required this.text,
    required this.ink,
    required this.fill,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppDimensions.detailMiniIconSize, color: ink),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
