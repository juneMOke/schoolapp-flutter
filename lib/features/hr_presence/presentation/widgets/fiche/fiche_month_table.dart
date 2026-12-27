import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_share_bar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_rate_ring.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_sort_header.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_identity.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau du mois : assiduité, retards, absences et profil.
class FicheMonthTable extends StatelessWidget {
  final HrPresenceProfilesState state;
  final List<HrAttendanceProfileRow> rows;
  final ValueChanged<String> onOpen;

  const FicheMonthTable({
    super.key,
    required this.state,
    required this.rows,
    required this.onOpen,
  });

  static const _agent = 32;
  static const _rate = 22;
  static const _late = 16;
  static const _absences = 16;
  static const _profile = 13;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget sort(int flex, String label, HrProfileSort sort) => Expanded(
      flex: flex,
      child: FicheSortHeader(label: label, sort: sort, state: state),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FicheHeaderBar(
          children: [
            sort(_agent, l10n.hrPresFileColAgent, HrProfileSort.name),
            sort(_rate, l10n.hrPresFileSortRate, HrProfileSort.rate),
            const SizedBox(width: AppSpacing.md),
            sort(_late, l10n.hrPresFileLate, HrProfileSort.late),
            sort(_absences, l10n.hrPresFileAbsences, HrProfileSort.absences),
            Expanded(
              flex: _profile,
              child: Text(
                l10n.hrPresFileColProfile.toUpperCase(),
                style: FicheHeaderBar.style,
              ),
            ),
            const SizedBox(width: AppDimensions.rowEyeSquare + AppSpacing.xs),
          ],
        ),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          EtRiseIn(
            key: ValueKey((
              row.agent.staffMemberId,
              state.sort,
              state.ascending,
            )),
            delay: etCascadeDelay(index),
            child: _line(context, l10n, row),
          ),
        ],
      ],
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    HrAttendanceProfileRow row,
  ) => FicheRowShell(
    row: row,
    onOpen: () => onOpen(row.agent.staffMemberId),
    builder: (context, eye) => ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.hrPresFileRowMin - 2 * AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            flex: _agent,
            child: Row(
              children: [
                FicheAvatar(row: row),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FicheAgentName(
                    row: row,
                    detail: HrPresenceFileLabels.role(l10n, row.agent),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
          ),
          Expanded(
            flex: _rate,
            child: Row(
              children: [
                FicheRateRing(
                  percent: row.presenceRatePct,
                  size: AppDimensions.hrPresFileRowRing,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: _share(l10n, row)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: _late,
            child: _figure(
              row.late,
              l10n.hrPresFileLateDetail(row.lateMinutes),
              l10n.hrPresFileLateNone,
              AppColors.presenceMarkLateInk,
            ),
          ),
          Expanded(
            flex: _absences,
            child: _figure(
              row.absences,
              l10n.hrPresFileAbsencesDetail(
                row.justifiedAbsences,
                row.unjustifiedAbsences,
              ),
              l10n.hrPresFileAbsenceNone,
              row.unjustifiedAbsences > 0
                  ? AppColors.presenceMarkAbsentInk
                  : AppColors.textSecondary,
            ),
          ),
          Expanded(
            flex: _profile,
            child: Align(
              alignment: Alignment.centerLeft,
              child: HrPresenceProfileBadge(profile: row.profile),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          eye,
        ],
      ),
    ),
  );

  /// La barre présence / retard / absence. Les retards comptent dans la
  /// présence : on les en sort.
  static Widget _share(AppLocalizations l10n, HrAttendanceProfileRow row) {
    final presence = row.presenceRatePct ?? 0;
    final late = (row.lateRatePct ?? 0).clamp(0, presence);
    final absent = row.presenceRatePct == null ? 0 : 100 - presence;
    return PresenceShareBar(
      onTimePct: presence - late,
      latePct: late,
      absentPct: absent,
      semanticsLabel: row.presenceRatePct == null
          ? null
          : l10n.hrPresFileShareA11y(presence - late, late, absent),
    );
  }

  static Widget _figure(int count, String detail, String none, Color ink) =>
      count == 0
      ? Text(
          none,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: AppTypography.titleSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              detail,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
}
