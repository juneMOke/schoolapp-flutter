import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_bloom.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_heat_cell.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_rate_ring.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_sort_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'année : une case par mois, colorée par le taux ; une case ouvre la
/// fenêtre sur son mois, le reste de la ligne sur l'année.
class FicheYearTable extends StatelessWidget {
  final HrPresenceProfilesState state;
  final List<HrAttendanceProfileRow> rows;
  final bool narrow;

  /// `null` : l'année ; sinon le mois `AAAA-MM`.
  final void Function(String agentId, String? month) onOpen;

  const FicheYearTable({
    super.key,
    required this.state,
    required this.rows,
    required this.narrow,
    required this.onOpen,
  });

  static const _agent = 5;
  static const _month = 2;

  /// À l'étroit, les cinq mois qui finissent au dernier mois commencé.
  static const int shortYear = 5;

  static List<String> shownMonths(
    List<HrAttendanceMonthSummary> months, {
    required bool narrow,
  }) {
    if (!narrow || months.length <= shortYear) {
      return [for (final month in months) month.month];
    }
    final last = months.lastIndexWhere(
      (month) => month.state != HrAttendanceMonthState.future,
    );
    final end = (last + 1).clamp(shortYear, months.length);
    return [
      for (final month in months.sublist(end - shortYear, end)) month.month,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final months = shownMonths(
      rows
          .map((row) => row.months)
          .firstWhere((months) => months.isNotEmpty, orElse: () => const []),
      narrow: narrow,
    );
    // Au téléphone, le nom passe au-dessus de ses cases : entier, et les
    // cases restent touchables.
    final stacked = HrWindow.isNarrow(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l10n, months, stacked),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          EtRiseIn(
            key: ficheRowKey(state, row),
            delay: etCascadeDelay(index),
            child: EtBloomScope(
              count: months.length,
              duration: AppMotion.hrPresFileHeat,
              step: AppMotion.hrPresFileDayStep,
              delay: etCascadeDelay(index),
              child: FicheRowShell(
                row: row,
                onOpen: () => onOpen(row.agent.staffMemberId, null),
                padding: EdgeInsets.symmetric(
                  horizontal: stacked ? AppSpacing.sm : AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                builder: (context, eye) => stacked
                    ? _stacked(l10n, row, months, eye)
                    : _line(l10n, row, months, eye),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _header(AppLocalizations l10n, List<String> months, bool stacked) {
    final cells = [
      for (final month in months)
        Expanded(
          flex: _month,
          child: Text(
            HrPresenceFileLabels.capitalized(
              HrPresenceFileLabels.shortMonth(l10n, month),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: FicheHeaderBar.style.copyWith(letterSpacing: 0),
          ),
        ),
    ];
    if (stacked) {
      return FicheHeaderBar(
        children: [
          ...cells,
          SizedBox(
            width: AppDimensions.hrPresFileCardRing,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                l10n.hrPresFileColYearShort.toUpperCase(),
                textAlign: TextAlign.center,
                style: FicheHeaderBar.style,
              ),
            ),
          ),
        ],
      );
    }
    return FicheHeaderBar(
      children: [
        Expanded(
          flex: _agent,
          child: FicheSortHeader(
            label: l10n.hrPresFileColAgent,
            sort: HrProfileSort.name,
            state: state,
          ),
        ),
        ...cells,
        SizedBox(
          width: AppDimensions.hrPresFileYearColumn,
          child: FicheSortHeader(
            label: l10n.hrPresFileColYear,
            sort: HrProfileSort.rate,
            state: state,
            centered: true,
          ),
        ),
        const SizedBox(width: AppDimensions.rowEyeSquare),
      ],
    );
  }

  List<Widget> _cells(HrAttendanceProfileRow row, List<String> months) {
    final byMonth = {for (final month in row.months) month.month: month};
    return [
      for (final (index, month) in months.indexed)
        Expanded(
          flex: _month,
          child: EtBloom(
            index: index,
            child: FicheHeatCell(
              row: row,
              month: month,
              summary: byMonth[month],
              onOpen: () => onOpen(row.agent.staffMemberId, month),
            ),
          ),
        ),
    ];
  }

  Widget _line(
    AppLocalizations l10n,
    HrAttendanceProfileRow row,
    List<String> months,
    Widget eye,
  ) => Row(
    children: [
      Expanded(
        flex: _agent,
        child: Row(
          children: [
            FicheAvatar(row: row),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: FicheAgentName(row: row)),
          ],
        ),
      ),
      ..._cells(row, months),
      SizedBox(
        width: AppDimensions.hrPresFileYearColumn,
        child: Center(
          child: FicheRateRing(
            percent: row.presenceRatePct,
            size: AppDimensions.hrPresFileRowRing,
          ),
        ),
      ),
      eye,
    ],
  );

  Widget _stacked(
    AppLocalizations l10n,
    HrAttendanceProfileRow row,
    List<String> months,
    Widget eye,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: FicheAgentName(row: row)),
          const SizedBox(width: AppSpacing.sm),
          eye,
        ],
      ),
      Row(
        children: [
          ..._cells(row, months),
          SizedBox(
            width: AppDimensions.hrPresFileCardRing,
            child: Center(
              child: FicheRateRing(
                percent: row.presenceRatePct,
                size: AppDimensions.hrPresFileRowRing,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
