import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_money.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_series.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/month_curves.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/totals_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Encaissements mois par mois », une monnaie à la fois. Le mois en cours est
/// en pointillé : il n'est pas fini, sa baisse n'en est pas une.
class CurvesPanel extends StatefulWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;
  final DateTime asOf;

  const CurvesPanel({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.asOf,
  });

  @override
  State<CurvesPanel> createState() => _CurvesPanelState();
}

class _CurvesPanelState extends State<CurvesPanel> {
  String _currency = SchoolMoney.currencies.first;

  @override
  Widget build(BuildContext context) {
    final schools = [
      for (final s in widget.dashboard.schools)
        if (s.monthly != null) s,
    ];
    if (schools.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final curves = [
      for (final series in SchoolSeries.of(schools, widget.looks, l10n))
        (series, series.monthly(_currency)),
    ];
    final months = {for (final (_, values) in curves) ...values.keys}.toList()
      ..sort();
    final month = CompareGrid.month(widget.asOf, l10n);
    String money(int cents) => SchoolMoney.full(MoneyAmount(_currency, cents));
    return ResultsPanel(
      icon: Icons.trending_up_rounded,
      tone: SchoolTone.good.ink,
      toneSoft: SchoolTone.good.soft,
      title: l10n.msCurvesTitle,
      subtitle: l10n.msCurvesLead(
        SchoolSeries.byProvince(schools.length)
            ? l10n.msByProvince
            : l10n.msBySchool,
        month[0].toUpperCase() + month.substring(1),
      ),
      action: ResultsSegmented<String>(
        value: _currency,
        options: [('USD', l10n.msDollars), ('CDF', l10n.msFrancs)],
        onChanged: (value) => setState(() => _currency = value),
      ),
      child: months.isEmpty
          ? Text(
              l10n.msNoCollection,
              style: const TextStyle(color: AppColors.textMutedAa),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MonthCurves(
                  key: ValueKey(_currency),
                  months: months,
                  isCurrent: (m) =>
                      m.year == widget.asOf.year &&
                      m.month == widget.asOf.month,
                  monthLabel: (m) {
                    final short = l10n.presenceMonthShort('${m.month}');
                    final label = short[0].toUpperCase() + short.substring(1);
                    return m.year == widget.asOf.year &&
                            m.month == widget.asOf.month
                        ? l10n.msUpTo(label, '${widget.asOf.day}')
                        : label;
                  },
                  valueLabel: money,
                  curves: [
                    for (final (series, values) in curves)
                      MonthCurve(series.label, series.color, [
                        for (final m in months) values[m] ?? 0,
                      ]),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final (series, values) in curves)
                      SeriesKey(
                        color: series.color,
                        label: series.label,
                        value: money(values.values.fold(0, (a, b) => a + b)),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
