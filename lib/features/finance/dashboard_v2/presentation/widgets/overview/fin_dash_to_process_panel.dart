import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/core/components/dashboard/todo_point_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B (R4) : un point n'apparaît que s'il compte au moins 1, dans
/// l'ordre de la spec ; chaque point ouvre la liste qui le compte (I3). Les
/// paiements en ligne sont hors de cette vague (U5).
class FinDashToProcessPanel extends StatelessWidget {
  final FinToProcess toProcess;
  final double width;
  final VoidCallback onNoReason;
  final VoidCallback onCancelled;

  const FinDashToProcessPanel({
    super.key,
    required this.toProcess,
    required this.width,
    required this.onNoReason,
    required this.onCancelled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = toProcess;
    final authors = t.withoutReasonAuthors.where((a) => a.trim().isNotEmpty);
    final points = [
      if (t.withoutReasonCount > 0)
        TodoPoint(
          icon: Icons.error_outline_rounded,
          tone: AppColors.finDashPointRed,
          toneSoft: AppColors.finDashPointRedSoft,
          title: l10n.finDashNoReasonTitle(
            t.withoutReasonCount,
            formatCount(t.withoutReasonCount),
          ),
          body: authors.isEmpty
              ? l10n.finDashNoReasonBodyAnon
              : l10n.finDashNoReasonBody(authors.join(', ')),
          actionLabel: l10n.finDashSee,
          onTap: onNoReason,
        ),
      if (t.cancelledCount > 0)
        TodoPoint(
          icon: Icons.cancel_outlined,
          tone: AppColors.finDashPointOcre,
          toneSoft: AppColors.finDashPointOcreSoft,
          title: l10n.finDashCancelledTitle(
            t.cancelledCount,
            formatCount(t.cancelledCount),
          ),
          body: l10n.finDashCancelledBody(
            FinDashLabels.amounts(t.cancelledAmounts, l10n),
          ),
          actionLabel: l10n.finDashSeeDetail,
          onTap: onCancelled,
        ),
      // Q4 : une annulation faite plus d'un jour après la perception.
      if (t.lateCancellationCount > 0)
        TodoPoint(
          icon: Icons.history_rounded,
          tone: AppColors.finDashPointOcre,
          toneSoft: AppColors.finDashPointOcreSoft,
          title: l10n.finDashLateTitle(
            t.lateCancellationCount,
            formatCount(t.lateCancellationCount),
          ),
          body: l10n.finDashLateBody,
          actionLabel: l10n.finDashSee,
          onTap: onCancelled,
        ),
      // U7 : aucune liste ne compte encore les remboursements ; le point
      // informe sans lien.
      if (t.refundsDueCount > 0)
        TodoPoint(
          icon: Icons.undo_rounded,
          tone: AppColors.finDashPointOcre,
          toneSoft: AppColors.finDashPointOcreSoft,
          title: l10n.finDashRefundsTitle(
            t.refundsDueCount,
            formatCount(t.refundsDueCount),
          ),
          body: l10n.finDashRefundsBody(
            FinDashLabels.amounts(t.refundsDueAmounts, l10n),
          ),
        ),
    ];
    final red = t.withoutReasonCount > 0;
    final perRow = width >= AppBreakpoints.sideBySideMin
        ? 3
        : width >= AppBreakpoints.detailCompactMax
        ? 2
        : 1;
    return ResultsPanel(
      icon: Icons.checklist_rounded,
      tone: AppColors.finDashPointRed,
      toneSoft: AppColors.finDashPointRedSoft,
      title: l10n.finDashToProcessTitle,
      subtitle: l10n.finDashToProcessSubtitle,
      wash: red ? AppColors.finDashToProcessWash : null,
      child: points.isEmpty
          ? Text(
              l10n.finDashNothingToProcess,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - (perRow - 1) * AppSpacing.md) / perRow;
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final p in points)
                      SizedBox(
                        width: w,
                        child: TodoPointCard(
                          point: p,
                          actionPlace: w < AppDimensions.finDashPointArrowMax
                              ? TodoPointAction.arrow
                              : TodoPointAction.end,
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
