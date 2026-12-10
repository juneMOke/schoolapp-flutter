import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_histogram.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La répartition des moyennes en 7 tranches, seuil marqué (C14). Toucher
/// une barre filtre le classement sur la tranche (I6).
class ClassResultsDistribution extends StatelessWidget {
  final List<ResultsBucket> buckets;
  final int seuil;
  final ValueChanged<ResultsBucket> onPick;

  const ClassResultsDistribution({
    super.key,
    required this.buckets,
    required this.seuil,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.stacked_bar_chart_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.surfaceAlt,
      title: l10n.rclDistributionTitle,
      subtitle: l10n.rclDistributionHint,
      child: ResultsHistogram(
        buckets: buckets,
        seuil: seuil,
        onPick: onPick,
        thresholdLabel: AppLocalizations.of(context)!.rclThreshold(seuil),
      ),
    );
  }
}
