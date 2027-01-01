import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_curve.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// À droite du taux (R12) : la réussite par cycle, niveau, classe ou cours —
/// ce qui compose le périmètre —, puis la courbe des périodes.
class ResultsRateShares extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ValueChanged<ResultsQuestion> onAsk;

  const ResultsRateShares({
    super.key,
    required this.dashboard,
    required this.onAsk,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = dashboard.detail;
    final groups = detail.groupes;
    final question = dashboard.entete.question;
    // Un seul cycle ne se compare à rien : on descend aux niveaux.
    final byCycle =
        question.scope == ResultsScope.school &&
        groups
                .where((g) => g.cycleId != null && g.tauxReussite != null)
                .length >
            1;
    final title = byCycle
        ? l10n.rdByCycle
        : switch (detail.kind) {
            ResultsDetailKind.level => l10n.rdByLevel,
            ResultsDetailKind.classroom => l10n.rdByClass,
            ResultsDetailKind.course => l10n.rdByCourse,
          };
    final scope = detail.kind.drillScope;
    final rows = byCycle
        ? [
            for (final g in groups)
              _share(
                context,
                g.cycleLibelle ?? '—',
                g.tauxReussite,
                g.cycleId == null
                    ? null
                    : () => onAsk(
                        question.withScope(ResultsScope.cycle, g.cycleId),
                      ),
              ),
          ]
        : [
            for (final g in groups)
              for (final line in g.lignes)
                _share(
                  context,
                  line.libelle,
                  line.tauxReussite,
                  scope == null
                      ? null
                      : () => onAsk(question.withScope(scope, line.id)),
                ),
          ];
    final head = AppTypography.resultsBannerControl.copyWith(
      color: AppColors.textSecondary,
    );
    final evolution = dashboard.evolution;
    final series = evolution.parCycle != null
        ? evolution.drawn
        : evolution.drawn.where((s) => s.principale).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rows.isNotEmpty) ...[
          Text(title, style: head),
          const SizedBox(height: AppSpacing.tight),
          ...rows,
          const SizedBox(height: AppSpacing.md),
        ],
        Text(l10n.rdRateByPeriod(ResultsUnitScope.of(context)), style: head),
        const SizedBox(height: AppSpacing.tight),
        if (evolution.unePeriodeSeulement || series.isEmpty)
          Text(
            l10n.rdCurveSoon(ResultsUnitScope.of(context)),
            style: AppTypography.resultsBannerText.copyWith(
              color: AppColors.textMutedAa,
            ),
          )
        else
          for (final s in series) ...[
            if (series.length > 1)
              Text(
                s.libelle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ResultsRateCurve(
              points: s.points!,
              selectedKey: dashboard.entete.cibleKey,
            ),
          ],
      ],
    );
  }

  Widget _share(
    BuildContext context,
    String label,
    double? rate,
    VoidCallback? onTap,
  ) => Semantics(
    button: onTap != null,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.rdFriseCellRadius),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: onTap == null
              ? AppDimensions.rdShareHeight
              : pointerTarget(context, AppDimensions.rdShareHeight),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
          child: Row(
            children: [
              Expanded(
                flex: 13,
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 16,
                child: ResultsGauge(
                  percent: rate,
                  color: resultsRateTone(rate, dashboard.entete.seuil),
                  track: AppColors.rdNeutralSoft,
                  height: AppDimensions.rdShareBar,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.rdShareValue,
                ),
                child: Text(
                  rate == null ? '—' : '${ResultsFormat.whole(rate)}%',
                  textAlign: TextAlign.end,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
