import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_tile.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par période » : la barre de l'élève et le trait de la classe. Une étape
/// sans note n'a pas de barre.
class ClassSheetPeriods extends StatelessWidget {
  final ClassResultsSheet sheet;

  const ClassSheetPeriods({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seuil = sheet.entete.seuil;
    final steps = [
      for (final p in sheet.progression)
        if (p.pourcentage != null || p.moyenneClasse != null) p,
    ];
    return ClassSheetCard(
      title: l10n.rcvSheetPeriods(ResultsUnitScope.of(context)),
      hint: l10n.rcvSheetPeriodsHint,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final p in steps) Expanded(child: _step(context, p, seuil)),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, ClassResultsProgressPoint p, int seuil) {
    const height = AppDimensions.rcvSheetChart;
    final tone = resultsRateTone(p.pourcentage, seuil);
    final value = p.pourcentage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height:
              height + MediaQuery.textScalerOf(context).scale(AppSpacing.lg),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              if (value != null)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value.clamp(0, 100) / 100),
                  duration: resultsMotion(context)
                      ? AppMotion.dashBars
                      : Duration.zero,
                  curve: AppMotion.outCurve,
                  builder: (context, t, label) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      label!,
                      Container(
                        height: height * t,
                        width: AppDimensions.rcvSheetBar,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(
                              AppDimensions.rdFriseCellRadius,
                            ),
                            bottom: Radius.circular(AppSpacing.xs / 2),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              tone,
                              Color.lerp(tone, AppColors.surfaceRaised, 0.35)!,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  child: Text(
                    ResultsFormat.rate(value, seuil),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              if (p.moyenneClasse != null)
                Positioned(
                  bottom: height * p.moyenneClasse!.clamp(0, 100) / 100 - 1,
                  child: const SizedBox(
                    width: AppDimensions.rcvSheetLine,
                    height: 2,
                    child: ColoredBox(color: AppColors.bleuProfond),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          p.code,
          style: AppTypography.rdMicro.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    );
  }
}
