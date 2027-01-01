import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_label.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_gauge.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_shares.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_split.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le panneau « Taux de réussite » (R12), en trois colonnes ; empilées quand
/// la place manque.
class ResultsRatePanel extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ValueChanged<ResultsQuestion> onAsk;

  const ResultsRatePanel({
    super.key,
    required this.dashboard,
    required this.onAsk,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final figures = dashboard.chiffresCles;
    final gauge = ResultsRateGauge(
      rate: figures.tauxReussite,
      seuil: header.seuil,
      comparison: figures.comparaison,
    );
    final split = ResultsRateSplit(dashboard: dashboard);
    final shares = ResultsRateShares(dashboard: dashboard, onAsk: onAsk);
    return ResultsBoardCard(
      large: true,
      wash: AppColors.rdRateWash,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            large: true,
            icon: Icons.grid_view_outlined,
            ink: AppColors.rdReadyInk,
            soft: AppColors.rdReadySoft,
            title: l10n.rdRateTitle(header.scopeLibelle),
            subtitle: l10n.rdRateSubtitle(
              resultsTimeLabel(dashboard),
              header.seuil,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              if (width >= AppBreakpoints.resultsRateThreeColumnsMin) {
                return Row(
                  children: [
                    Expanded(child: gauge),
                    const SizedBox(width: AppDimensions.rdStatColumnGap),
                    Expanded(child: split),
                    const SizedBox(width: AppDimensions.rdStatColumnGap),
                    Expanded(child: shares),
                  ],
                );
              }
              const gap = SizedBox(height: AppDimensions.rdHeroGap);
              if (width >= AppBreakpoints.resultsFiltersRowMin) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: gauge),
                        const SizedBox(width: AppDimensions.rdStatColumnGap),
                        Expanded(child: split),
                      ],
                    ),
                    gap,
                    shares,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [gauge, gap, split, gap, shares],
              );
            },
          ),
        ],
      ),
    );
  }
}
