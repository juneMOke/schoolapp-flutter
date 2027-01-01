import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_cycle_row.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Répartition par cycle » : une ligne par cycle, qui se déplie.
class ClassDashCyclesPanel extends StatelessWidget {
  final ClassDashFigures figures;
  final String? openCycle;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onChart;
  final ValueChanged<String> onFilter;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashCyclesPanel({
    super.key,
    required this.figures,
    required this.openCycle,
    required this.onToggle,
    required this.onChart,
    required this.onFilter,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final largest = figures.cycles
        .map((c) => c.load.total)
        .fold(0, math.max<int>);
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.clsDashCyclesTitle,
      subtitle: l10n.clsDashCyclesHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          ClassDashLegend(others: figures.load.others > 0),
          for (final (i, cycle) in figures.cycles.indexed)
            DashboardArrival(
              index: i,
              child: ClassDashCycleRow(
                cycle: cycle,
                share: largest == 0 ? 0 : cycle.load.total / largest,
                percent: ClassDashFigures.percent(
                  cycle.load.total,
                  figures.load.total,
                ),
                open: cycle.key == openCycle,
                onToggle: () => onToggle(cycle.key),
                onChart: () => onChart(cycle.key),
                onFilter: () => onFilter(cycle.key),
                onClass: onClass,
              ),
            ),
        ],
      ),
    );
  }
}
