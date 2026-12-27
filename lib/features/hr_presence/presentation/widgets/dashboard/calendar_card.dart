import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_bloom.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/calendar_cells.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Calendrier de présence » : une ligne par agent, une case par jour de
/// classe. Une case ouvre le registre de son jour, l'œil la fenêtre de
/// l'agent. Quand la place manque, les noms restent et les jours glissent.
class CalendarCard extends StatelessWidget {
  static const DataTableTone _tone = DataTableTone(
    header: AppColors.terreCuite,
    headerInk: AppColors.surfaceRaised,
    headerInkSorted: AppColors.surfaceRaised,
    zebra: AppColors.hrPresDashCalendarZebra,
    border: AppColors.border,
  );

  final HrAttendanceCalendar calendar;
  final ValueChanged<String> onDay;
  final ValueChanged<HrAttendanceAgent> onAgent;

  const CalendarCard({
    super.key,
    required this.calendar,
    required this.onDay,
    required this.onAgent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.grid_view_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.hrPresDashCalendar,
      subtitle: l10n.hrPresDashCalendarHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashPager(
            total: calendar.staff.length,
            question: calendar.days,
            builder: (from, to) =>
                _table(context, calendar.staff.sublist(from, to)),
          ),
          const SizedBox(height: AppSpacing.md),
          _legend(l10n),
        ],
      ),
    );
  }

  static Widget _legend(AppLocalizations l10n) => DashLegend(
    entries: [
      (
        label: l10n.hrPresDashOnTime,
        color: HrPresenceDashLabels.cellColor(HrAttendanceCell.present),
        count: null,
      ),
      (
        label: l10n.hrPresDashLate,
        color: HrPresenceDashLabels.cellColor(HrAttendanceCell.late),
        count: null,
      ),
      (
        label: l10n.hrPresDashLegendJustified,
        color: HrPresenceDashLabels.cellColor(HrAttendanceCell.absentJustified),
        count: null,
      ),
      (
        label: l10n.hrPresDashLegendUnjustified,
        color: HrPresenceDashLabels.cellColor(
          HrAttendanceCell.absentUnjustified,
        ),
        count: null,
      ),
      (label: l10n.hrPresDashNotMarked, color: null, count: null),
    ],
  );

  Widget _table(BuildContext context, List<HrAttendanceCalendarRow> rows) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = HrWindow.isNarrow(context);
    final agent = narrow
        ? AppDimensions.hrPresDashCalendarAgentNarrow
        : AppDimensions.hrPresDashCalendarAgent;
    // Au doigt, une case se touche ; à la souris, elle tient la maquette.
    final slot = expectsPhysicalKeyboard
        ? AppDimensions.hrPresDashCellSlot
        : AppDimensions.minTouchTarget;
    final eye = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.minTouchTarget);
    final days = calendar.days;
    final widths = <double?>[agent, for (final _ in days) slot, null, eye];
    final headers = [
      l10n.hrPresenceColAgent,
      for (final day in days) _dayLabel(l10n, day),
      '',
      l10n.hrPresDashCalendarDetail,
    ];
    final ink = AppTypography.labelSmall.copyWith(
      color: _tone.headerInk,
      fontWeight: FontWeight.w700,
    );
    // Le cadre se peint par-dessus : une ligne teintée le couvrirait.
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(borderRadius: AppRadius.brMd),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: _tone.border),
      ),
      child: EteeloColumnTable(
        flush: true,
        minWidth: agent + slot * days.length + eye + 2 * AppSpacing.sm,
        widths: widths,
        frozenFirstColumn: true,
        tone: _tone,
        headers: headers,
        headerWidgets: {
          for (final (index, text) in headers.indexed)
            index: Text(
              text,
              maxLines: 1,
              softWrap: false,
              textAlign: index == 0 ? TextAlign.start : TextAlign.center,
              style: ink,
            ),
        },
        rowCount: rows.length,
        row: (context, index) {
          final row = rows[index];
          return ResultsCascade(
            key: ValueKey(row.agent.staffMemberId),
            index: index,
            stagger: AppMotion.rowStagger,
            child: EtBloomScope(
              count: days.length,
              duration: AppMotion.hrPresFileDay,
              step: AppMotion.hrPresFileDayStep,
              delay: etCascadeDelay(index, step: AppMotion.rowStagger),
              child: EteeloColumnTableRow(
                widths: widths,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                hoverBackground: AppColors.finFeesDateSoft,
                hoverAccent: AppColors.bleuProfond,
                focusOutline: AppColors.orDoux,
                onTap: () => onAgent(row.agent),
                cells: [
                  CalendarAgentCell(agent: row.agent, compact: narrow),
                  for (final (i, day) in days.indexed)
                    CalendarDayCell(
                      cell: i < row.cells.length
                          ? row.cells[i]
                          : HrAttendanceCell.off,
                      day: day,
                      index: i,
                      agent: row.agent,
                      onTap: () => onDay(day),
                    ),
                  const SizedBox.shrink(),
                  Center(
                    child: EteeloRowEyeButton(
                      tooltip: l10n.hrPresDashOpenAgent(
                        HrPresenceDashLabels.name(row.agent),
                      ),
                      onPressed: () => onAgent(row.agent),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// « M1 ».
  static String _dayLabel(AppLocalizations l10n, String day) {
    final date = DateTime.tryParse(day);
    return date == null
        ? day
        : l10n.hrPresDashCalendarDay('${date.weekday}', date.day);
  }
}
