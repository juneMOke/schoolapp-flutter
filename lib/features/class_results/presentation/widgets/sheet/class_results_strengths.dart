import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Points forts (les trois meilleurs cours) ou À renforcer (les trois plus
/// faibles), sur les pourcentages du serveur ; l'ordre du serveur départage.
class ClassResultsStrengths extends StatelessWidget {
  static const count = 3;

  final ClassResultsSheet sheet;
  final bool strong;

  const ClassResultsStrengths({
    super.key,
    required this.sheet,
    required this.strong,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scored = [
      for (final c in sheet.cours)
        if (c.pourcentage != null) c,
    ];
    final sorted = [...scored]
      ..sort(
        (a, b) => strong
            ? b.pourcentage!.compareTo(a.pourcentage!)
            : a.pourcentage!.compareTo(b.pourcentage!),
      );
    // Peu de cours : À renforcer ne reprend pas un point fort.
    final best = {
      for (final c in ([
        ...scored,
      ]..sort((a, b) => b.pourcentage!.compareTo(a.pourcentage!))).take(count))
        c.ligneBaremeId,
    };
    final shown = [
      for (final c in sorted)
        if (strong || !best.contains(c.ligneBaremeId)) c,
    ].take(count).toList();
    final seuil = sheet.entete.seuil;
    return ResultsPanel(
      icon: strong ? Icons.auto_awesome_outlined : Icons.error_outline,
      tone: strong ? AppColors.vertSavane : AppColors.rtbDownInk,
      toneSoft: strong ? AppColors.rtbClosedSoft : AppColors.rtbDownSoft,
      title: strong ? l10n.rclSheetStrengths : l10n.rclSheetToImprove,
      subtitle: sheet.entete.cibleLibelle,
      child: shown.isEmpty
          ? Text(
              l10n.rclSheetNothing,
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
            )
          : Column(
              children: [
                for (final c in shown)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacingXS,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: AppDimensions.rclStrengthLabelWidth,
                          child: Text(
                            c.libelle,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        Expanded(
                          child: ResultsGauge(
                            percent: c.pourcentage,
                            color: c.pourcentage! < seuil
                                ? AppColors.rtbFail
                                : AppColors.rtbGood,
                            height: AppDimensions.rclStrengthBar,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        Text(
                          ClassResultsFormat.percentTenth(
                            l10n,
                            c.pourcentage,
                            seuil: seuil,
                          ),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
