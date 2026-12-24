import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe : sa saisie, sa jauge, ce qui manque. Touchée, elle ouvre
/// « Ce qui manque ».
class ResultsClosureClassCard extends StatelessWidget {
  final ResultsClassReadiness item;
  final VoidCallback onTap;

  const ResultsClosureClassCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = item.prete || item.scellee;
    final look = ResultsFillLook.of(
      l10n,
      ready
          ? ResultsFillState.ready
          : item.etat == ResultsFillState.unknown
          ? ResultsFillState.late
          : item.etat,
    );
    final radius = BorderRadius.circular(AppDimensions.rdFigureRadius);
    return Semantics(
      button: true,
      child: Material(
        color: look.soft,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: look.cell),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppDimensions.rdFriseGap,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.classe,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.bleuProfond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      ready
                          ? look.label
                          : '${ResultsFormat.whole(item.saisiePercent)} %',
                      style: AppTypography.labelMedium.copyWith(
                        color: look.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.tight),
                ResultsGauge(
                  percent: ready ? 100 : item.saisiePercent,
                  color: look.color,
                  track: look.cell,
                  height: AppDimensions.rdCloseGauge,
                ),
                if (!ready) ...[
                  const SizedBox(height: AppSpacing.tight),
                  Text(
                    l10n.rdMissing(item.notesManquantes),
                    style: AppTypography.rdMicro.copyWith(
                      color: AppColors.textMutedAa,
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
