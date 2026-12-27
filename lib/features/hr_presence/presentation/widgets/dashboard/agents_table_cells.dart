import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_rate_tone.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui : l'avatar, le nom, et la fonction là où elle n'a pas sa colonne.
class AgentsTableName extends StatelessWidget {
  final HrAttendanceAgent agent;
  final bool withJob;

  const AgentsTableName({super.key, required this.agent, this.withJob = false});

  @override
  Widget build(BuildContext context) => Row(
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
}

/// La jauge et le taux, au ton du taux.
class AgentsTableRate extends StatelessWidget {
  final HrAttendanceKpis kpis;

  const AgentsTableRate({super.key, required this.kpis});

  static PresenceTone toneOf(HrAttendanceKpis kpis) =>
      switch (kpis.presenceRatePct) {
        null => PresenceTone.of(PresenceStatus.none),
        final rate => PresenceRateTone.of(rate / 100),
      };

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(kpis);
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
