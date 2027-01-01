import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À surveiller » : qui a une absence non justifiée ou trois retards, du
/// plus grave au moins grave ; chacun ouvre sa fenêtre. Personne : rien.
class FicheWatch extends StatefulWidget {
  final List<HrAttendanceProfileRow> rows;
  final ValueChanged<String> onOpen;

  const FicheWatch({super.key, required this.rows, required this.onOpen});

  /// Ce qu'on montre avant « Voir les autres ».
  static const int shortList = 6;

  @override
  State<FicheWatch> createState() => _FicheWatchState();
}

class _FicheWatchState extends State<FicheWatch> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = widget.rows;
    final hidden = rows.length - FicheWatch.shortList;
    final shown = _all ? rows : rows.take(FicheWatch.shortList).toList();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.presenceMarkAbsentBorder),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: AppSpacing.lg,
                color: AppColors.presenceMarkAbsentInk,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    '${l10n.hrPresFileWatch} · ${rows.length}',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hrPresFileWatchHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final row in shown)
                _WatchedAgent(
                  row: row,
                  onTap: () => widget.onOpen(row.agent.staffMemberId),
                ),
            ],
          ),
          if (hidden > 0)
            TextButton(
              onPressed: () => setState(() => _all = !_all),
              child: Text(
                _all
                    ? l10n.hrPresFileWatchLess
                    : l10n.hrPresFileWatchMore(hidden),
              ),
            ),
        ],
      ),
    );
  }
}

class _WatchedAgent extends StatelessWidget {
  final HrAttendanceProfileRow row;
  final VoidCallback onTap;

  const _WatchedAgent({required this.row, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grave = row.unjustifiedAbsences > 0;
    final tone = PresenceTone.of(
      grave ? PresenceStatus.absent : PresenceStatus.late,
    );
    final reason = [
      if (grave) l10n.hrPresFileWatchUnjustified(row.unjustifiedAbsences),
      if (row.late > 0) l10n.hrPresFileWatchLate(row.late, row.lateMinutes),
    ].join(' · ');
    return Semantics(
      button: true,
      child: Material(
        color: tone.soft,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: tone.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.tight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    HrPresenceFileLabels.fullName(row.agent),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    reason,
                    style: AppTypography.labelSmall.copyWith(color: tone.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
