import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La synthèse du périmètre (R6) : l'anneau, les classes prêtes, la barre
/// prête / presque / en retard, et les trois manques.
class ResultsFillSummary extends StatelessWidget {
  final ResultsFilling filling;
  final String scopeLabel;

  const ResultsFillSummary({
    super.key,
    required this.filling,
    required this.scopeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = filling.counts;
    final worst = filling.late > 0 || filling.almost > 0
        ? AppColors.rdAlmost
        : AppColors.rdReady;
    final muted = AppTypography.finance.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w400,
    );
    return ResultsBoardCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide =
              constraints.maxWidth >= AppBreakpoints.resultsFillSummaryRowMin;
          final lead = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ResultsFillRing(
                percent: counts.percent,
                color: worst,
                size: wide ? AppDimensions.rdRing : AppDimensions.rdRingCompact,
                stroke: AppDimensions.rdRingStroke,
                caption: l10n.rdEntered,
                style: AppTypography.rdRingFigure.copyWith(
                  fontSize: wide ? null : AppTypography.headlineLarge.fontSize,
                  color: AppColors.bleuProfond,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rdReadyOf(filling.ready, filling.classes),
                      style: AppTypography.rdSerif.copyWith(
                        fontSize: wide
                            ? null
                            : AppTypography.titleLarge.fontSize,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: formatCount(counts.filled),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.bleuProfond,
                            ),
                          ),
                          TextSpan(
                            text: l10n.rdEnteredOf(
                              formatCount(counts.expected),
                            ),
                          ),
                        ],
                      ),
                      style: muted,
                    ),
                  ],
                ),
              ),
            ],
          );
          final figures = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StateBar(filling: filling),
              const SizedBox(height: AppSpacing.md),
              ResultsFillFigures(
                gap: wide ? AppDimensions.rdFriseGap : AppSpacing.tight,
                figures: [
                  ResultsFillFigure(
                    value: counts.missing,
                    label: l10n.rdFigMissing,
                    ink: AppColors.rdLateInk,
                  ),
                  ResultsFillFigure(
                    value: counts.emptyCourses,
                    label: l10n.rdFigEmptyCourses,
                    ink: AppColors.rdLateInk,
                  ),
                  ResultsFillFigure(
                    value: counts.incompleteStudents,
                    label: l10n.rdFigStudents,
                    ink: AppColors.rdAlmostInk,
                  ),
                ],
              ),
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsBoardHead(
                icon: Icons.edit_outlined,
                title: l10n.rdFillTitle(ResultsFillLook.stage(filling.stage)),
                subtitle: l10n.rdFillSubtitle(scopeLabel),
              ),
              if (wide)
                Row(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.42,
                      ),
                      child: lead,
                    ),
                    const SizedBox(width: AppDimensions.rdSide),
                    Expanded(child: figures),
                  ],
                )
              else ...[
                lead,
                const SizedBox(height: AppDimensions.rdTilePad),
                figures,
              ],
            ],
          );
        },
      ),
    );
  }
}

/// La part des classes prêtes, presque prêtes, en retard. Elle pousse à
/// l'arrivée ; les nombres sont dits par la légende « Par niveau ».
class _StateBar extends StatelessWidget {
  final ResultsFilling filling;

  const _StateBar({required this.filling});

  @override
  Widget build(BuildContext context) {
    final parts = [
      (filling.ready, AppColors.rdReady),
      (filling.almost, AppColors.rdAlmost),
      (filling.late, AppColors.rdLate),
    ].where((p) => p.$1 > 0).toList();
    const end = Radius.circular(AppDimensions.rdSummaryBar / 2);
    const join = Radius.circular(AppDimensions.rdSummaryBarJoin);
    Widget bar(double t) => SizedBox(
      height: AppDimensions.rdSummaryBar,
      child: parts.isEmpty
          ? const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.rdNeutralSoft,
                borderRadius: BorderRadius.all(end),
              ),
            )
          : FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: t,
              child: Row(
                children: [
                  for (final (i, (count, color)) in parts.indexed) ...[
                    if (i > 0)
                      const SizedBox(width: AppDimensions.rdSummaryBarGap),
                    Expanded(
                      flex: count,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.horizontal(
                            left: i == 0 ? end : join,
                            right: i == parts.length - 1 ? end : join,
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
    return ExcludeSemantics(
      child: resultsMotion(context)
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.travel,
              curve: AppMotion.glide,
              builder: (context, t, _) => bar(t),
            )
          : bar(1),
    );
  }
}
