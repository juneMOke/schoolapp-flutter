import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Progression par période » : une barre par période (l'élève), un trait
/// (la moyenne de la classe). Les périodes de la sélection sont foncées ;
/// une période à venir est un cadre pointillé vide. Les barres montent à
/// l'arrivée, sauf si l'appareil réduit les animations.
class ClassResultsProgressChart extends StatelessWidget {
  final ClassResultsSheet sheet;
  final ResultsFrise frise;
  final Object? replayKey;

  const ClassResultsProgressChart({
    super.key,
    required this.sheet,
    required this.frise,
    this.replayKey,
  });

  /// Les périodes couvertes par la cible : la case elle-même, toutes celles
  /// d'un groupe, toutes à l'année.
  static Set<String> selectedKeys(ResultsFrise frise, String cibleKey) {
    for (final group in frise.groupes) {
      if (group.cibleKey == cibleKey) {
        return {for (final c in group.cases) c.cibleKey};
      }
      for (final c in group.cases) {
        if (c.cibleKey == cibleKey) return {cibleKey};
      }
    }
    return {for (final c in frise.cases) c.cibleKey};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = selectedKeys(frise, sheet.entete.cibleKey);
    final motion = resultsMotion(context);
    return ResultsPanel(
      icon: Icons.trending_up,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.surfaceAlt,
      title: l10n.rclSheetProgress,
      subtitle: l10n.rclSheetProgressHint,
      child: SizedBox(
        height:
            AppDimensions.rclProgressHeight + AppDimensions.rtbChartAxis * 2,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final point in sheet.progression)
              Expanded(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(Object.hash(replayKey, point.cibleKey)),
                  tween: Tween(begin: motion ? 0 : 1, end: 1),
                  duration: motion ? AppMotion.entranceSlow : Duration.zero,
                  curve: AppMotion.outCurve,
                  builder: (context, t, _) => _Bar(
                    point: point,
                    selected: selected.contains(point.cibleKey),
                    grow: t,
                    seuil: sheet.entete.seuil,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final ClassResultsProgressPoint point;
  final bool selected;
  final double grow;
  final int seuil;

  const _Bar({
    required this.point,
    required this.selected,
    required this.grow,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = point.pourcentage;
    final classLine = point.moyenneClasse;
    // La hauteur des barres suit la place laissée par les libellés (texte
    // agrandi) ; leur largeur, celle de la colonne (téléphone).
    Widget bar(double height, double width) => pct == null
        ? Container(
            width: (width - AppDimensions.spacingM).clamp(
              AppDimensions.spacingS,
              AppDimensions.rclProgressBarWidth,
            ),
            height: height,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.rtbCellUpcomingBorder),
              borderRadius: BorderRadius.circular(
                AppDimensions.rtbHistogramBarRadius,
              ),
            ),
          )
        : SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: (width - AppDimensions.spacingM).clamp(
                    AppDimensions.spacingS,
                    AppDimensions.rclProgressBarWidth,
                  ),
                  height: (height * pct.clamp(0, 100) / 100 * grow).clamp(
                    AppDimensions.rtbHistogramMinBar,
                    height,
                  ),
                  decoration: BoxDecoration(
                    // Sous le seuil, la barre passe au rouge (foncé si sélectionnée).
                    color: pct < seuil
                        ? (selected ? AppColors.rtbFail : AppColors.rclHeat40)
                        : (selected ? AppColors.rtbMid : AppColors.rclHeat60),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.rtbHistogramBarRadius,
                    ),
                  ),
                ),
                if (classLine != null)
                  Positioned(
                    bottom: height * classLine.clamp(0, 100) / 100,
                    // Un repère court, à peine plus large que la barre.
                    child: Container(
                      width:
                          (width - AppDimensions.spacingM).clamp(
                            AppDimensions.spacingS,
                            AppDimensions.rclProgressBarWidth,
                          ) +
                          AppDimensions.spacingS,
                      height: AppDimensions.rclProgressLine,
                      color: AppColors.bleuProfond,
                    ),
                  ),
              ],
            ),
          );
    return Semantics(
      label:
          '${point.code} ${ClassResultsFormat.percentTenth(l10n, pct, seuil: seuil)}',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            ClassResultsFormat.percentTenth(l10n, pct, seuil: seuil),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Align(
                alignment: Alignment.bottomCenter,
                child: bar(box.maxHeight, box.maxWidth),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          Text(
            point.code,
            style: AppTextStyles.caption.copyWith(
              color: selected ? AppColors.bleuProfond : AppColors.textMuted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
