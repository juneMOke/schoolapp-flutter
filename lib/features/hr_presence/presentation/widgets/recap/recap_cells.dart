import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 3 / 4 j » et sa barre ; pour un vacataire à l'heure, « 3 j prestés ·
/// 8 h » : il n'a pas de jours attendus.
class RecapPresenceCell extends StatelessWidget {
  final HrAttendanceRecapRow row;
  final double barWidth;

  const RecapPresenceCell({
    super.key,
    required this.row,
    this.barWidth = AppDimensions.hrPresRecapBarWidth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodyMedium.copyWith(
      color: AppColors.textMutedAa,
    );
    final hourly = row.agent.isHourly;
    final text = Text.rich(
      TextSpan(
        text: '${row.presences}',
        style: muted.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(
            text: hourly
                ? l10n.hrPresRecapDaysWorked(
                    PresenceLabels.hours(l10n, row.workedMinutes),
                  )
                : l10n.hrPresRecapDaysOf(row.classDays),
            style: muted,
          ),
        ],
      ),
    );
    if (hourly) return text;
    final share = row.classDays == 0
        ? 0.0
        : (row.presences / row.classDays).clamp(0.0, 1.0);
    return Semantics(
      label: l10n.hrPresRecapDaysA11y(row.presences, row.classDays),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          text,
          SizedBox(
            width: barWidth,
            height: AppDimensions.hrPresRecapBar,
            child: ClipRRect(
              borderRadius: AppRadius.brPill,
              child: ColoredBox(
                color: AppColors.finFeesDateSoft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: share),
                  duration: etDuration(context, AppDimensions.hrPresRecapFill),
                  curve: AppMotion.outCurve,
                  builder: (context, value, child) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value,
                    child: child,
                  ),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.brPill,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.vertSavane,
                          AppColors.hrPresRecapBarEnd,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// « 1 NJ » « 2 J » « 1 ret. · 37 min », ou « Aucune ».
class RecapAbsencesCell extends StatelessWidget {
  final HrAttendanceRecapRow row;

  const RecapAbsencesCell({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pills = [
      if (row.unjustifiedAbsences > 0)
        _pill(
          l10n.hrPresenceRecapUnjustified(row.unjustifiedAbsences),
          AppColors.presenceMarkAbsent,
          AppColors.textOnDark,
        ),
      if (row.justifiedAbsences > 0)
        _pill(
          l10n.hrPresenceRecapJustified(row.justifiedAbsences),
          AppColors.presenceMarkPresentSoft,
          AppColors.presenceMarkPresentInk,
        ),
      if (row.late > 0)
        _pill(
          l10n.hrPresRecapLates(row.late, row.lateMinutes),
          AppColors.presenceMarkLateSoft,
          AppColors.presenceMarkLateInk,
        ),
      if (row.unscored > 0)
        _pill(
          l10n.hrPresRecapUnscored(row.unscored),
          AppColors.presenceMarkNoneSoft,
          AppColors.presenceMarkNoneInk,
        ),
    ];
    if (pills.isEmpty) {
      return Text(
        l10n.hrPresenceRecapNoAbsence,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      );
    }
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: pills,
    );
  }

  static Widget _pill(String text, Color fill, Color ink) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Text(
      text,
      style: AppTypography.labelSmall.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
