import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 33/80 », sa jauge et son pourcentage.
class CoteTotalValue extends StatelessWidget {
  final String obtained;
  final String max;
  final int? percent;

  /// Noir par défaut ; l'encre du domaine dans sa bande.
  final Color obtainedInk;

  /// L'encre du pourcentage et de sa jauge ; `null` si rien n'est rempli.
  final Color? percentInk;

  /// Dans la bande d'un domaine : un cran plus petit.
  final bool band;
  final bool dense;

  const CoteTotalValue({
    super.key,
    required this.obtained,
    required this.max,
    required this.percent,
    required this.percentInk,
    this.obtainedInk = AppColors.noirChaud,
    this.band = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = percentInk ?? AppColors.textMutedAa;
    final size = band ? null : AppTypography.bodyMedium.fontSize;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: obtained,
                    style: TextStyle(
                      color: obtainedInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: '/$max',
                    style: const TextStyle(
                      color: AppColors.textMutedAa,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              softWrap: false,
              style: AppTypography.coteGridFigure.copyWith(fontSize: size),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: dense
              ? AppDimensions.coteMeterWidthDense
              : AppDimensions.coteMeterWidth,
          height: AppDimensions.coteMeterHeight,
          child: ClipRRect(
            borderRadius: AppRadius.brPill,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (percent ?? 0).clamp(0, 100) / 100),
              duration: AppMotion.standard,
              curve: AppMotion.outCurve,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                borderRadius: AppRadius.brPill,
                backgroundColor: AppColors.papier,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.tight),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.coteTotalPercentMin,
          ),
          child: Text(
            percent == null ? '—' : l10n.cotePercent(percent!),
            maxLines: 1,
            textAlign: TextAlign.end,
            style: AppTypography.coteGridFigure.copyWith(
              color: color,
              fontSize: AppTypography.labelMedium.fontSize,
            ),
          ),
        ),
      ],
    );
  }
}
