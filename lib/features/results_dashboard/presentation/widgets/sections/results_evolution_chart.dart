import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_evolution_data.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La courbe des moyennes par période (spec §4.3) : une ligne par série,
/// la principale plus épaisse ; le dernier tronçon en pointillés quand la
/// période est en cours ; la ligne rouge du seuil ; la bande or des périodes
/// choisies. Toucher une série dans la légende la masque ou la montre.
class ResultsEvolutionChart extends StatefulWidget {
  final List<ResultsEvolutionSeries> series;
  final int seuil;

  /// Les codes des périodes de la cible choisie (« P3 », « P4 »).
  final Set<String> selectedCodes;

  const ResultsEvolutionChart({
    super.key,
    required this.series,
    required this.seuil,
    required this.selectedCodes,
  });

  @override
  State<ResultsEvolutionChart> createState() => _ResultsEvolutionChartState();
}

class _ResultsEvolutionChartState extends State<ResultsEvolutionChart> {
  final Set<int> _hidden = {};

  List<ResultsEvolutionSeries> get _drawable => [
    for (final s in widget.series)
      if (s.points != null && s.points!.isNotEmpty) s,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = _drawable;
    if (series.isEmpty) return const SizedBox.shrink();
    final codes = [for (final p in series.first.points!) p.code];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: compact
                  ? AppDimensions.rtbChartHeightCompact
                  : AppDimensions.rtbChartHeight,
              child: ChartEntrance(
                builder: (context, motion) => LineChart(
                  ResultsEvolutionData(
                    l10n: l10n,
                    series: series,
                    codes: codes,
                    hidden: _hidden,
                    seuil: widget.seuil,
                    selectedCodes: widget.selectedCodes,
                  ).build(motion),
                  duration: motion.duration,
                  curve: motion.curve,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingS),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingXS,
              children: [
                for (final (i, s) in series.indexed)
                  _legendChip(i, s, toggleable: series.length > 1),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              l10n.rtbEvolutionDashed,
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        );
      },
    );
  }

  Color _colorOf(int i) => resultsSeriesColor(i);

  /// Une série montrée : bordure à sa couleur, pastille pleine, texte
  /// foncé. Masquée : puce pâle, pastille creuse, texte barré. La couleur du
  /// thème (terre cuite) n'y sert pas : elle effaçait la pastille de la
  /// série de même teinte.
  Widget _legendChip(
    int i,
    ResultsEvolutionSeries s, {
    required bool toggleable,
  }) {
    final shown = !_hidden.contains(i);
    final color = _colorOf(i);
    return FilterChip(
      selected: shown,
      showCheckmark: false,
      avatar: Container(
        width: AppDimensions.rtbLegendDot,
        height: AppDimensions.rtbLegendDot,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: shown ? color : null,
          border: Border.all(
            color: shown ? color : AppColors.textMuted,
            width: AppDimensions.rtbLegendBorder,
          ),
        ),
      ),
      label: Text(s.libelle),
      labelStyle: AppTextStyles.caption.copyWith(
        color: shown ? AppColors.textPrimary : AppColors.textMuted,
        fontWeight: shown ? FontWeight.w600 : FontWeight.w400,
        decoration: shown ? null : TextDecoration.lineThrough,
      ),
      selectedColor: AppColors.surfaceRaised,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: shown ? color : AppColors.border,
        width: shown ? AppDimensions.rtbLegendBorder : AppDimensions.rtbDivider,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: toggleable
          ? (on) => setState(() => on ? _hidden.remove(i) : _hidden.add(i))
          : null,
    );
  }
}
