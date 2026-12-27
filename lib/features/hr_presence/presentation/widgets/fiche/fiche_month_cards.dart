import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_parts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_rate_ring.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_identity.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le mois sous 900 : une carte par agent, son nom entier.
class FicheMonthCards extends StatelessWidget {
  final HrPresenceProfilesState state;
  final List<HrAttendanceProfileRow> rows;
  final ValueChanged<String> onOpen;

  const FicheMonthCards({
    super.key,
    required this.state,
    required this.rows,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          EtRiseIn(
            key: ficheRowKey(state, row),
            delay: etCascadeDelay(index),
            child: FicheRowShell(
              row: row,
              onOpen: () => onOpen(row.agent.staffMemberId),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.md,
              ),
              builder: (context, eye) => Row(
                children: [
                  FicheRateRing(
                    percent: row.presenceRatePct,
                    size: AppDimensions.hrPresFileCardRing,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FicheAgentName(row: row, detail: row.agent.jobTitle),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.tight,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            HrPresenceProfileBadge(profile: row.profile),
                            if (row.late > 0)
                              FicheChip(
                                label: l10n.hrPresFileWatchLate(
                                  row.late,
                                  row.lateMinutes,
                                ),
                                status: PresenceStatus.late,
                              ),
                            if (row.absences > 0)
                              FicheChip(
                                label: l10n.hrPresFileCardAbsences(
                                  row.absences,
                                ),
                                status: PresenceStatus.absent,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  eye,
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
