import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_label.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _rowLine = Divider(
  height: 1,
  thickness: 1,
  indent: AppSpacing.md,
  endIndent: AppSpacing.md,
  color: AppColors.rdRowLine,
);

/// Les classes sous la moyenne du périmètre, la plus basse d'abord (R15).
Future<void> showWeakClasses(BuildContext context, ResultsDashboard dashboard) {
  final average = dashboard.aSurveiller.classesSousMoyenne?.moyenne;
  final classes = [
    for (final c in dashboard.classement)
      if (c.moyenne != null && average != null && c.moyenne! < average) c,
  ]..sort((a, b) => a.moyenne!.compareTo(b.moyenne!));
  final l10n = AppLocalizations.of(context)!;
  return ResultsBoardDialog.show<void>(
    context,
    (_) => ResultsBoardDialog(
      eyebrow: resultsTimeLabel(dashboard),
      title: l10n.rdListClasses(
        ResultsFormat.whole(average),
        dashboard.entete.scopeLibelle,
      ),
      subtitle: l10n.rdListClassesHint,
      child: SingleChildScrollView(
        child: ResultsBoardListCard(
          child: Column(
            children: [
              for (final (i, c) in classes.indexed) ...[
                if (i > 0) _rowLine,
                _WeakClass(
                  classe: c,
                  average: average!,
                  onTap: () => openResultsClass(context, dashboard, c),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _WeakClass extends StatelessWidget {
  final ResultsRankedClass classe;
  final double average;
  final VoidCallback onTap;

  const _WeakClass({
    required this.classe,
    required this.average,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.rdFilterHeight),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: AppDimensions.rdRingDialog,
                  child: Text(
                    classe.classe,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rdClassName.copyWith(
                      fontSize: AppTypography.titleSmall.fontSize,
                      color: AppColors.bleuProfond,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    [
                      if (classe.niveau.isNotEmpty) classe.niveau,
                      if (classe.tauxReussite != null)
                        l10n.rdPassRate(
                          ResultsFormat.whole(classe.tauxReussite),
                        ),
                    ].join(' · '),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.rdListPercent,
                  ),
                  child: Text(
                    '${ResultsFormat.whole(classe.moyenne)} %',
                    textAlign: TextAlign.end,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.rdListDelta,
                  ),
                  child: Text(
                    textAlign: TextAlign.end,
                    l10n.rtbDeltaPts(
                      '${classe.moyenne!.round() - average.round()}',
                    ),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.rdLateInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: AppDimensions.rdTabIcon,
                  color: AppColors.textMutedAa,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
