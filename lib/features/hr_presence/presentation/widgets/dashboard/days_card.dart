import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/day_column.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Présence jour par jour » : une colonne par jour de classe, empilée par
/// statut ; un jour ouvre son registre. Au-delà de 31 jours, une colonne par
/// mois, qui n'ouvre rien.
class DaysCard extends StatelessWidget {
  final HrAttendanceDashboard dashboard;
  final ValueChanged<String> onDay;

  const DaysCard({super.key, required this.dashboard, required this.onDay});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final monthly = dashboard.granularity == HrAttendanceGranularity.month;
    return ResultsPanel(
      icon: Icons.calendar_today_outlined,
      tone: AppColors.presenceMarkPresent,
      toneSoft: AppColors.presenceMarkPresentSoft,
      title: monthly
          ? l10n.hrPresenceChartTitleMonth
          : l10n.hrPresenceChartTitleDay,
      subtitle: monthly ? l10n.hrPresDashMonthsHint : l10n.hrPresDashDaysHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _chart(context, l10n, monthly: monthly),
          const SizedBox(height: AppSpacing.md),
          DashLegend(
            entries: [
              (
                label: l10n.hrPresDashOnTime,
                color: HrPresenceDashLabels.onTime,
                count: null,
              ),
              (
                label: l10n.hrPresDashLate,
                color: HrPresenceDashLabels.late,
                count: null,
              ),
              (
                label: l10n.hrPresDashAbsents,
                color: HrPresenceDashLabels.absent,
                count: null,
              ),
              (label: l10n.hrPresDashNotMarked, color: null, count: null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chart(
    BuildContext context,
    AppLocalizations l10n, {
    required bool monthly,
  }) {
    final dates = MaterialLocalizations.of(context);
    final bars = dashboard.series;
    final highest = bars.fold(0, (max, bar) {
      final total = DayColumn.totalOf(bar);
      return total > max ? total : max;
    });
    return LayoutBuilder(
      builder: (context, box) {
        final slot = bars.isEmpty
            ? AppDimensions.hrPresDashDaySlotMax
            : (box.maxWidth / bars.length).clamp(
                MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.minTouchTarget),
                AppDimensions.hrPresDashDaySlotMax,
              );
        // À l'envers : quand la place manque, on arrive sur les derniers
        // jours, et l'on glisse vers le début de la période.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: ChartEntrance(
              count: bars.length,
              stagger: AppMotion.dashBarStagger,
              builder: (context, motion) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (index, bar) in bars.indexed)
                    SizedBox(
                      width: slot,
                      child: DayColumn(
                        bar: bar,
                        highest: highest,
                        growth: motion.lerpValueAt(index, 1),
                        label: HrPresenceDashLabels.barLabel(
                          bar,
                          dashboard.granularity,
                          l10n,
                        ),
                        sentence: HrPresenceDashLabels.barSentence(
                          bar,
                          dashboard.granularity,
                          l10n,
                          dates,
                        ),
                        onTap: monthly ? null : () => onDay(bar.key),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
