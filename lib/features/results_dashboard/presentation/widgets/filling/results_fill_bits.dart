import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La pastille d'état (« En retard »).
class ResultsFillPill extends StatelessWidget {
  final ResultsFillState state;
  final bool short;

  const ResultsFillPill({super.key, required this.state, this.short = false});

  @override
  Widget build(BuildContext context) {
    final look = ResultsFillLook.of(AppLocalizations.of(context)!, state);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.xs / 2 + 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(look.icon, size: AppDimensions.rdStateIcon, color: look.ink),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                short ? look.shortLabel : look.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: look.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un point de couleur, puis un texte (« Prête 12 », « ● 3 »).
class ResultsFillDot extends StatelessWidget {
  final Color color;
  final String text;
  final TextStyle style;

  const ResultsFillDot({
    super.key,
    required this.color,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const SizedBox.square(dimension: AppDimensions.rdDotSmall),
      ),
      const SizedBox(width: AppSpacing.xs + 1),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    ],
  );
}

/// L'anneau de saisie avec son pourcentage au centre ; « — » quand rien n'est
/// attendu.
class ResultsFillRing extends StatelessWidget {
  final int? percent;
  final Color color;
  final double size;
  final double stroke;
  final TextStyle style;

  /// « saisies », sous le nombre des grands anneaux.
  final String? caption;

  const ResultsFillRing({
    super.key,
    required this.percent,
    required this.color,
    required this.size,
    required this.stroke,
    required this.style,
    this.caption,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: ResultsRing(
            fraction: (percent ?? 0) / 100,
            size: size,
            stroke: stroke,
            color: color,
            completeColor: color,
            track: AppColors.rdNeutralSoft,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(stroke + AppSpacing.xs / 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ResultsCount(
                  value: percent?.toDouble(),
                  format: (v) => '${v.round()}%',
                  style: style,
                ),
                if (caption != null)
                  Text(
                    caption!,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.rdNeutralInk,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Un nombre dans sa case beige (« 106 notes manquantes »).
class ResultsFillFigure extends StatelessWidget {
  final int value;
  final String label;

  /// L'encre quand le nombre n'est pas nul ; nul, il passe au vert.
  final Color ink;

  const ResultsFillFigure({
    super.key,
    required this.value,
    required this.label,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: ResultsHero.isNarrow(context)
          ? AppDimensions.rdFriseGap
          : AppDimensions.rdTilePad,
      vertical: AppSpacing.sm + 1,
    ),
    decoration: BoxDecoration(
      color: AppColors.rdFigure,
      borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResultsCount(
          value: value.toDouble(),
          format: (v) => formatCount(v),
          style: AppTypography.headlineMedium.copyWith(
            fontFamily: AppTypography.rdTab.fontFamily,
            fontWeight: FontWeight.w700,
            color: value == 0 ? AppColors.rdReadyInk : ink,
          ),
        ),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

/// Les compteurs côte à côte, de même hauteur ; empilés quand un mot n'y
/// tiendrait plus (téléphone en gros texte).
class ResultsFillFigures extends StatelessWidget {
  final double gap;
  final List<ResultsFillFigure> figures;

  const ResultsFillFigures({
    super.key,
    required this.gap,
    required this.figures,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final width =
          (constraints.maxWidth - gap * (figures.length - 1)) / figures.length;
      if (width < AppDimensions.rdFigureMin * scale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, f) in figures.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
                child: f,
              ),
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, f) in figures.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: f),
            ],
          ],
        ),
      );
    },
  );
}
