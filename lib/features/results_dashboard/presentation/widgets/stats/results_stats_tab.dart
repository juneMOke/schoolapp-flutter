import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_label.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_provisional_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_scope_filters.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_alerts_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_classes_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_top_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Statistiques » (R11 à R15) : les filtres et le temps choisi, le
/// taux de réussite, les classes, les meilleurs, les alertes.
class ResultsStatsTab extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;

  /// `null` : sans droit d'ouvrir le palmarès.
  final VoidCallback? onPalmares;

  const ResultsStatsTab({
    super.key,
    required this.dashboard,
    required this.catalog,
    required this.onAsk,
    required this.onPalmares,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final time = resultsTimeLabel(dashboard);
    const gap = SizedBox(height: AppSpacing.lg);
    final top = ResultsCascade(
      index: 2,
      child: ResultsTopPanel(
        title: l10n.rdTopTitle(header.scopeLibelle),
        subtitle: header.provisoire
            ? l10n.rdRanksProvisional(time)
            : l10n.rdRanksFinal(time),
        students: dashboard.meilleurs,
        showClass: header.scope != ResultsScope.classroom,
        seuil: header.seuil,
        onPalmares: onPalmares,
      ),
    );
    final classes = dashboard.classement.isEmpty
        ? null
        : ResultsCascade(
            index: 1,
            child: ResultsClassesPanel(dashboard: dashboard),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsScopeFilters(
          catalog: catalog,
          question: header.question,
          onAsk: onAsk,
          classOnceLevel: true,
          trailing: ResultsTimePill(dashboard: dashboard),
        ),
        const SizedBox(height: AppDimensions.rdTilePad),
        if (header.provisoire) ...[
          ResultsProvisionalNote(dashboard: dashboard),
          const SizedBox(height: AppDimensions.rdTilePad),
        ],
        ResultsCascade(
          index: 0,
          child: ResultsRatePanel(dashboard: dashboard, onAsk: onAsk),
        ),
        gap,
        LayoutBuilder(
          builder: (context, constraints) =>
              classes != null &&
                  constraints.maxWidth >=
                      AppBreakpoints.resultsPanelsSideBySideMin
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: classes),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: top),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (classes != null) ...[classes, gap],
                    top,
                  ],
                ),
        ),
        gap,
        ResultsCascade(
          index: 3,
          child: ResultsAlertsPanel(dashboard: dashboard),
        ),
      ],
    );
  }
}

/// « 4ème période (P4) · définitif », en vert ; provisoire, en ocre.
class ResultsTimePill extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsTimePill({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final time = resultsTimeLabel(dashboard);
    final (ink, soft) = header.provisoire
        ? (AppColors.rdAlmostInk, AppColors.rdAlmostSoft)
        : (AppColors.rdReadyInk, AppColors.rdReadySoft);
    return DecoratedBox(
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.tight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              header.provisoire
                  ? Icons.schedule_rounded
                  : Icons.lock_outline_rounded,
              size: AppDimensions.rdStateIcon,
              color: ink,
            ),
            const SizedBox(width: AppSpacing.tight),
            Flexible(
              child: Text(
                header.provisoire
                    ? l10n.rdProvisional(time)
                    : l10n.rdFinal(time),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
