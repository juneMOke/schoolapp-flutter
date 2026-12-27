import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_rate_tone.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les lignes de « Assiduité par agent » : un tableau, ou une carte par agent
/// sous 600 dp.
class AgentsTable extends StatelessWidget {
  final List<HrAttendanceStaffRow> rows;
  final ValueChanged<HrAttendanceAgent> onAgent;

  const AgentsTable({super.key, required this.rows, required this.onAgent});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context),
  );

  static PresenceTone _toneOf(HrAttendanceKpis kpis) =>
      switch (kpis.presenceRatePct) {
        null => PresenceTone.of(PresenceStatus.none),
        final rate => PresenceRateTone.of(rate / 100),
      };

  Widget _row(
    int index,
    HrAttendanceStaffRow row,
    List<double?> widths,
    List<Widget> cells,
  ) => ResultsCascade(
    key: ValueKey(row.agent.staffMemberId),
    index: index,
    stagger: AppMotion.rowStagger,
    child: EteeloColumnTableRow(
      widths: widths,
      onTap: () => onAgent(row.agent),
      accent: _toneOf(row.kpis).color,
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      cells: cells,
    ),
  );

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const widths = <double?>[
      null,
      AppDimensions.hrPresDashJobWidth,
      AppDimensions.hrPresDashRateWidth,
      AppDimensions.hrPresDashLateWidth,
      AppDimensions.hrPresDashAbsenceWidth,
      AppDimensions.hrPresDashAbsenceWidth,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.hrPresDashTableMinWidth,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: const {2, 3, 4, 5},
      headers: [
        l10n.hrPresenceColAgent,
        l10n.hrPresenceColJob,
        l10n.hrPresenceColRate,
        l10n.hrPresenceColLate,
        l10n.hrPresenceColJustified,
        l10n.hrPresenceColUnjustified,
        '',
      ],
      rowCount: rows.length,
      row: (context, index) {
        final row = rows[index];
        final kpis = row.kpis;
        return _row(index, row, widths, [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.hrPresDashRowInner,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: _agent(row.agent),
            ),
          ),
          Text(
            row.agent.jobTitle?.trim() ?? '',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _Rate(kpis: kpis),
          ),
          _figure(_late(l10n, kpis), AppColors.presenceMarkLateInk),
          _figure(_count(l10n, kpis.justifiedAbsences), AppColors.financeInk),
          _figure(
            _count(l10n, kpis.unjustifiedAbsences),
            AppColors.presenceMarkAbsentInk,
          ),
          _eye(l10n, row.agent),
        ]);
      },
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        for (final (index, row) in rows.indexed)
          _row(
            index,
            row,
            const [null, AppDimensions.minTouchTarget],
            [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _agent(row.agent, withJob: true),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Rate(kpis: row.kpis),
                      _labelled(
                        l10n.hrPresenceColLate,
                        _late(l10n, row.kpis),
                        AppColors.presenceMarkLateInk,
                      ),
                      _labelled(
                        l10n.hrPresenceColJustified,
                        _count(l10n, row.kpis.justifiedAbsences),
                        AppColors.financeInk,
                      ),
                      _labelled(
                        l10n.hrPresenceColUnjustified,
                        _count(l10n, row.kpis.unjustifiedAbsences),
                        AppColors.presenceMarkAbsentInk,
                      ),
                    ],
                  ),
                ],
              ),
              _eye(l10n, row.agent),
            ],
          ),
      ],
    );
  }

  static Widget _agent(HrAttendanceAgent agent, {bool withJob = false}) => Row(
    children: [
      PersonAvatar(
        firstName: agent.firstName ?? '',
        lastName: agent.lastName,
        personId: agent.staffMemberId,
        size: AppDimensions.hrPresDashAvatar,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              HrPresenceDashLabels.name(agent),
              style: AppTypography.finance.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (agent.jobTitle?.trim() case final job?
                when withJob && job.isNotEmpty)
              Text(
                job,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _eye(AppLocalizations l10n, HrAttendanceAgent agent) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.hrPresDashOpenAgent(HrPresenceDashLabels.name(agent)),
      onPressed: () => onAgent(agent),
    ),
  );

  /// « 1 · 37 min » ; `null` : aucun, la case dit « — ».
  static String? _late(AppLocalizations l10n, HrAttendanceKpis kpis) =>
      kpis.late == 0
      ? null
      : l10n.hrPresenceLateCell(kpis.late, kpis.lateMinutes);

  static String? _count(AppLocalizations l10n, int count) =>
      count == 0 ? null : '$count';

  static Widget _figure(String? value, Color color) => Builder(
    builder: (context) => Text(
      value ?? AppLocalizations.of(context)!.hrPresenceNoValue,
      textAlign: TextAlign.end,
      style: EteeloColumnTableRow.figures(
        color: value == null ? AppColors.textMutedAa : color,
        strong: value != null,
      ),
    ),
  );

  static Widget _labelled(String label, String? value, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: AppTypography.labelSmall.copyWith(color: AppColors.textMutedAa),
      ),
      const SizedBox(width: AppSpacing.xs),
      _figure(value, color),
    ],
  );
}

/// La jauge et le taux, au ton du taux.
class _Rate extends StatelessWidget {
  final HrAttendanceKpis kpis;

  const _Rate({required this.kpis});

  @override
  Widget build(BuildContext context) {
    final tone = AgentsTable._toneOf(kpis);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: AppDimensions.hrPresDashRateBar,
          child: DashBar(value: kpis.presenceRatePct ?? 0, color: tone.color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          HrPresenceDashLabels.percent(
            kpis.presenceRatePct,
            AppLocalizations.of(context)!,
          ),
          style: EteeloColumnTableRow.figures(color: tone.ink, strong: true),
        ),
      ],
    );
  }
}
