import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case colorée ; au survol elle grossit un peu et s'ombre (0,15 s).
class ClassResultsHeatCell extends StatelessWidget {
  final double? value;
  final VoidCallback onTap;

  /// La largeur de la colonne ; élargie quand le tableau a la place.
  final double width;

  /// « élève, cours, 73 % » pour le lecteur d'écran.
  final String semanticLabel;

  const ClassResultsHeatCell({
    super.key,
    required this.value,
    required this.onTap,
    required this.semanticLabel,
    this.width = AppDimensions.rclHeatCellWidth,
  });

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color ink) = ClassResultsFormat.heat(value);
    final motion = resultsMotion(context);
    // La case colorée fait 32 dp ; toute la hauteur de la ligne (48 dp)
    // reste à toucher.
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: AppDimensions.minTouchTarget,
          child: Center(
            child: ResultsHover(
              builder: (context, hovered) => AnimatedScale(
                scale: hovered && motion ? AppDimensions.rclHeatHoverScale : 1,
                duration: motion ? AppMotion.fast : Duration.zero,
                child: Material(
                  color: fill,
                  elevation: hovered && motion
                      ? AppDimensions.spacingXS / 2
                      : 0,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.rclHeatCellRadius,
                  ),
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.rclHeatCellRadius,
                    ),
                    child: SizedBox(
                      width: width - AppDimensions.spacingS,
                      height: AppDimensions.rclHeatCellHeight,
                      child: Center(
                        child: Text(
                          value == null ? '—' : ResultsFormat.whole(value),
                          style: AppTextStyles.body.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La moyenne de la classe pour un cours et ses élèves sous 50 ; elle
/// apparaît avec un léger rebond.
class ClassResultsCourseAverage extends StatelessWidget {
  final ClassResultsCourse course;
  final Object? replayKey;
  final double width;

  const ClassResultsCourseAverage({
    super.key,
    required this.course,
    this.replayKey,
    this.width = AppDimensions.rclHeatCellWidth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final under = course.sousLaMoitie;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ResultsPop(
            key: ValueKey(replayKey),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingS,
                vertical: AppDimensions.spacingXS / 2,
              ),
              decoration: BoxDecoration(
                color: ClassResultsFormat.heat(course.moyenneClasse).$1,
                borderRadius: BorderRadius.circular(
                  AppDimensions.rclHeatCellRadius,
                ),
              ),
              child: Text(
                ClassResultsFormat.percent(l10n, course.moyenneClasse),
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.bleuProfond,
                ),
              ),
            ),
          ),
          // Une case de 76 dp : la mention se réduit plutôt que de passer
          // à la ligne et déborder.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              under == 0 ? l10n.rclNoneUnder : l10n.rclUnder50(under),
              maxLines: 1,
              style: AppTextStyles.caption.copyWith(
                color: under == 0 ? AppColors.textMuted : AppColors.rtbDownInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// « Couleurs : » et les six tranches.
class ClassResultsHeatLegend extends StatelessWidget {
  const ClassResultsHeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTextStyles.caption.copyWith(color: AppColors.textMuted);
    return Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingXS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.rclHeatLegend, style: style),
        for (final (label, sample) in ClassResultsFormat.heatLegend)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingS,
              vertical: AppDimensions.spacingXS / 2,
            ),
            decoration: BoxDecoration(
              color: ClassResultsFormat.heat(sample).$1,
              borderRadius: BorderRadius.circular(
                AppDimensions.rclHeatCellRadius,
              ),
            ),
            child: Text(
              label,
              style: style.copyWith(color: ClassResultsFormat.heat(sample).$2),
            ),
          ),
      ],
    );
  }
}
