import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bar_column.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bar_tooltip.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_bucket_range.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_chart_frame.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_chart_scale.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les barres d'une devise : décaissé, engagé posé dessus, année précédente
/// en pointillé derrière. Le survol ou un premier toucher montre le détail ;
/// toucher la barre montrée ouvre ses sorties.
class ExpenseBarsChart extends StatefulWidget {
  final ExpenseOverview overview;
  final ExpenseOverviewCurrency block;
  final Color ink;
  final void Function(
    ExpenseDateRange days,
    ExpenseOverviewCurrency block,
    bool salaries,
  )
  onBucket;

  const ExpenseBarsChart({
    super.key,
    required this.overview,
    required this.block,
    required this.ink,
    required this.onBucket,
  });

  @override
  State<ExpenseBarsChart> createState() => _ExpenseBarsChartState();
}

class _ExpenseBarsChartState extends State<ExpenseBarsChart> {
  static const int _maxLabels = 12;

  int? _active;

  List<ExpenseOverviewBucket> get _series => widget.block.series;

  @override
  void didUpdateWidget(ExpenseBarsChart old) {
    super.didUpdateWidget(old);
    if (old.block.series.length != _series.length) _active = null;
  }

  ExpenseDateRange _days(int i) => ExpenseBucketRange.of(
    _series,
    i,
    last: widget.overview.context.periodEnd,
  );

  bool _opens(int i) => _series[i].disbursed > 0;

  void _tap(int i) {
    if (_active == i && _opens(i)) {
      widget.onBucket(
        _days(i),
        widget.block,
        (_series[i].ofWhichSalaries ?? 0) > 0,
      );
      return;
    }
    setState(() => _active = i);
  }

  List<String> _lines(int i) {
    final l10n = AppLocalizations.of(context)!;
    final b = _series[i];
    String money(int cents) =>
        ExpenseRegisterLabels.amount(cents, widget.block.currency);
    final salaries = b.ofWhichSalaries ?? 0;
    return [
      if (b.disbursed > 0)
        [
          l10n.depTdbTipOut(money(b.disbursed)),
          if (salaries > 0) l10n.depTdbOfSalaries(money(salaries)),
        ].join(' · ')
      else if (_days(i).from.isAfter(widget.overview.today))
        ExpenseBucketRange.isMonth(b)
            ? l10n.depTdbTipFuture
            : l10n.depTdbTipFutureDays
      else
        l10n.depTdbTipNone,
      if (b.committed > 0) l10n.depTdbLegendCommitted(money(b.committed)),
      if (b.previousYear case final previous?)
        l10n.depTdbTipPrevious(
          ExpenseOverviewLabels.previousLabel(
            l10n,
            widget.overview.context.schoolYear,
          ),
          money(previous),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scale = ExpenseChartScale.of([
      for (final b in _series) ...[b.total, b.previousYear ?? 0],
    ]);
    final active = _active;
    return ExpenseChartFrame(
      scale: scale,
      child: LayoutBuilder(
        builder: (context, box) {
          final column = _series.isEmpty
              ? box.maxWidth
              : box.maxWidth / _series.length;
          final every = (_series.length / _maxLabels).ceil().clamp(1, 1 << 20);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ChartEntrance(
                stagger: AppMotion.dashBarStagger,
                count: _series.length,
                builder: (context, motion) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, b) in _series.indexed)
                      Expanded(
                        child: ExpenseBarColumn(
                          bucket: b,
                          scale: scale,
                          grown: motion.lerpValueAt(i, 1),
                          ink: widget.ink,
                          active: active == i,
                          label: i % every == 0 || b.current
                              ? ExpenseOverviewLabels.bucket(
                                  context,
                                  b,
                                  tight:
                                      column <
                                      AppDimensions.depTdbValueLabelMin,
                                )
                              : '',
                          // Trop serrées, les valeurs se liraient mal : la
                          // bulle les porte.
                          value:
                              b.total > 0 &&
                                  column >= AppDimensions.depTdbValueLabelMin
                              ? ExpenseOverviewLabels.shortMoney(
                                  context,
                                  b.total,
                                  widget.block.currency,
                                )
                              : null,
                          semanticLabel: [
                            ExpenseOverviewLabels.days(context, _days(i)),
                            ..._lines(i),
                          ].join(', '),
                          onHover: (hovered) => setState(
                            () => _active = hovered
                                ? i
                                : _active == i
                                ? null
                                : _active,
                          ),
                          onTap: () => _tap(i),
                        ),
                      ),
                  ],
                ),
              ),
              if (active != null && active < _series.length)
                _tooltip(context, active, column, box.maxWidth),
            ],
          );
        },
      ),
    );
  }

  Widget _tooltip(BuildContext context, int i, double column, double width) {
    final l10n = AppLocalizations.of(context)!;
    final tip = AppDimensions.depTdbTooltipWidth.clamp(0, width).toDouble();
    final left = (column * (i + 0.5) - tip / 2).clamp(0, width - tip);
    return Positioned(
      left: left.toDouble(),
      width: tip,
      bottom: ExpenseChartFrame.plotHeight + AppDimensions.depTdbLabelRow,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ExpenseBarTooltip(
            title: ExpenseOverviewLabels.days(context, _days(i)),
            lines: _lines(i),
            action: _opens(i) ? l10n.depTdbTipOpen : null,
          ),
        ),
      ),
    );
  }
}
