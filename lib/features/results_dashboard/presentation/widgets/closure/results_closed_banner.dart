import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « P5 est clôturée. » : ce qu'on peut faire aussitôt (R17). Il surgit après
/// une clôture réussie.
class ResultsClosedBanner extends StatelessWidget {
  final String code;
  final VoidCallback? onPalmares;
  final VoidCallback? onReports;

  const ResultsClosedBanner({
    super.key,
    required this.code,
    required this.onPalmares,
    required this.onReports,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final base = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textSecondary,
    );
    final words = Row(
      children: [
        Container(
          width: AppDimensions.rdStatMedallion,
          height: AppDimensions.rdStatMedallion,
          decoration: BoxDecoration(
            color: AppColors.bleuArdoise,
            borderRadius: BorderRadius.circular(
              AppDimensions.rdMedallionRadius,
            ),
          ),
          child: const Icon(
            Icons.print_outlined,
            size: AppDimensions.rdMedallionIcon,
            color: AppColors.surfaceRaised,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: base,
              children: [
                TextSpan(
                  text: '${l10n.rdClosedLead(code)} ',
                  style: const TextStyle(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: l10n.rdClosedText(ResultsUnitScope.of(context))),
              ],
            ),
          ),
        ),
      ],
    );
    final actions = [
      if (onPalmares != null)
        ResultsBoardButton(
          icon: Icons.workspace_premium_outlined,
          label: l10n.rtbPalmares,
          height: AppDimensions.rdFilterHeight,
          onPressed: onPalmares,
        ),
      if (onReports != null)
        ResultsBoardButton(
          primary: true,
          icon: Icons.description_outlined,
          label: l10n.rdMakeReports(code),
          height: AppDimensions.rdFilterHeight,
          onPressed: onReports,
        ),
    ];
    return Semantics(
      liveRegion: true,
      child: ResultsPop(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.rdAlertBlue, AppColors.surfaceRaised],
            ),
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.rdAlertBlueLine),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.rdTilePad),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <
                    AppBreakpoints.resultsFillRowMin *
                        MediaQuery.textScalerOf(context).scale(1)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      words,
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: actions,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: words),
                    for (final a in actions) ...[
                      const SizedBox(width: AppSpacing.md),
                      a,
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
