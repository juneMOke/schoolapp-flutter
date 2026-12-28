import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chart.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_segments.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Effectifs par niveau » : un cycle à la fois, choisi ici, sans lien avec
/// le filtre du tableau.
class ClassDashLevelsPanel extends StatefulWidget {
  final ClassDashFigures figures;
  final ClassDashCycle cycle;
  final ValueChanged<String> onCycle;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashLevelsPanel({
    super.key,
    required this.figures,
    required this.cycle,
    required this.onCycle,
    required this.onClass,
  });

  @override
  State<ClassDashLevelsPanel> createState() => _ClassDashLevelsPanelState();
}

class _ClassDashLevelsPanelState extends State<ClassDashLevelsPanel> {
  /// Le graphique entre du côté du cycle choisi ; au premier affichage, il
  /// est à sa place.
  double _from = 0;

  int _rank(String key) =>
      widget.figures.cycles.indexWhere((c) => c.key == key);

  @override
  void didUpdateWidget(ClassDashLevelsPanel old) {
    super.didUpdateWidget(old);
    if (old.cycle.key == widget.cycle.key) return;
    _from = _rank(widget.cycle.key) > _rank(old.cycle.key)
        ? AppSpacing.xl
        : -AppSpacing.xl;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cycle = widget.cycle;
    final style = ClassDashCycleStyle.of(cycle.family);
    final narrow = classDashNarrow(context);
    final segments = ClassDashSegments<String>(
      semanticLabel: l10n.clsDashChartCycle,
      selected: cycle.key,
      onSelected: widget.onCycle,
      segments: [
        for (final c in widget.figures.cycles)
          ClassDashSegment(
            value: c.key,
            label: narrow
                ? ClassDashCycleStyle.codeOf(c.family, c.name, l10n)
                : ClassDashCycleStyle.nameOf(c.family, c.name, l10n),
            fullLabel: ClassDashCycleStyle.nameOf(c.family, c.name, l10n),
            count: c.rows.length,
            icon: ClassDashCycleStyle.of(c.family).icon,
            tone: ClassDashCycleStyle.of(c.family).ink,
          ),
      ],
    );
    return ResultsPanel(
      icon: Icons.grid_view_outlined,
      tone: style.ink,
      toneSoft: style.soft,
      title: l10n.clsDashLevelsTitle,
      subtitle: l10n.clsDashLevelsHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (narrow) ...[
            segments,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ClassDashLegend(others: cycle.load.others > 0),
            ),
          ] else
            Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: segments,
                  ),
                ),
                ClassDashLegend(others: cycle.load.others > 0),
              ],
            ),
          EtRiseIn(
            key: ValueKey(cycle.key),
            offset: Offset(_from, 0),
            child: ClassDashChart(cycle: cycle, onClass: widget.onClass),
          ),
          _stats(l10n, narrow),
        ],
      ),
    );
  }

  Widget _stats(AppLocalizations l10n, bool narrow) {
    final cycle = widget.cycle;
    final total = cycle.load.total;
    final average = ClassDashFigures.averageOf(total, cycle.rows.length);
    final stats = [
      _Stat(l10n.clsDashStudents, formatCount(total)),
      _Stat(l10n.clsDashClasses, formatCount(cycle.rows.length)),
      _Stat(l10n.clsDashAveragePerClass, ClassDashTexts.average(average, l10n)),
      _Stat(
        l10n.clsDashGirls,
        l10n.clsDashPercent(ClassDashFigures.percent(cycle.load.girls, total)),
      ),
    ];
    Widget row(List<Widget> cells) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [for (final c in cells) Expanded(child: c)],
      ),
    );
    return Column(
      spacing: AppSpacing.sm,
      children: narrow
          ? [row(stats.sublist(0, 2)), row(stats.sublist(2))]
          : [row(stats)],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppDimensions.clsDashRowPadV,
      ),
      decoration: const BoxDecoration(
        color: AppColors.clsDashStat,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.labelCaps.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
