import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// ‹ « Semaine du 11 au 16 janvier · Reprise des cours » › et, à côté, le
/// raccourci vers la semaine en cours — ou vers la reprise quand on y est.
class WeekStepper extends StatelessWidget {
  final DateTime monday;
  final DateTime thisWeek;

  /// La semaine de la reprise des cours ; `null` : inconnue.
  final DateTime? resumption;
  final ValueChanged<int> onShift;

  /// Aller au lundi donné.
  final ValueChanged<DateTime> onWeek;

  /// Toute la ligne (téléphone).
  final bool expand;

  const WeekStepper({
    super.key,
    required this.monday,
    required this.thisWeek,
    required this.onShift,
    required this.onWeek,
    this.resumption,
    this.expand = false,
  });

  bool get _isResumption => monday == resumption && monday != thisWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weeks = CalendarDays.between(thisWeek, monday) ~/ 7;
    final hint = weeks == 0
        ? l10n.classTimetableThisWeek
        : _isResumption
        ? l10n.agdTtResume
        : weeks > 0
        ? l10n.agdTtWeeksAhead(weeks)
        : l10n.agdTtWeeksAgo(-weeks);
    final resumption = this.resumption;
    final shortcut = weeks != 0
        ? (l10n.classTimetableThisWeek, thisWeek)
        : resumption != null && resumption != thisWeek
        ? (l10n.agdTtResumeShort, resumption)
        : null;
    final label = Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            TimetableDates.week(context, monday),
            maxLines: expand ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: _isResumption
                  ? AppColors.terreCuiteInk
                  : AppColors.textMuted,
              fontWeight: _isResumption ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
    final jump = switch (shortcut) {
      null => null,
      (final text, final target) => TextButton(
        onPressed: () => onWeek(target),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.bleuArdoise,
          minimumSize: const Size.square(AppDimensions.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          textStyle: AppTypography.labelSmall.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(text),
      ),
    };
    // En grand texte, le raccourci passe dessous : la semaine se lit entière.
    final stacked =
        expand &&
        MediaQuery.textScalerOf(context).scale(1) >
            AppDimensions.agdTtTextScaleStacked;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.agendaRail,
        borderRadius: BorderRadius.all(
          Radius.circular(AppDimensions.agendaSegmentRailRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              _Step(
                icon: Icons.chevron_left_rounded,
                tooltip: l10n.classTimetablePreviousWeek,
                onPressed: () => onShift(-1),
              ),
              Flexible(
                fit: expand ? FlexFit.tight : FlexFit.loose,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: label,
                ),
              ),
              _Step(
                icon: Icons.chevron_right_rounded,
                tooltip: l10n.classTimetableNextWeek,
                onPressed: () => onShift(1),
              ),
              if (jump != null && !stacked)
                jump
              else if (!expand)
                const SizedBox(width: AppSpacing.xs),
            ],
          ),
          if (stacked) ?jump,
        ],
      ),
    );
  }
}

/// Une flèche blanche de 34 dp dans sa cible de 48.
class _Step extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _Step({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(
      width: AppDimensions.minTouchTarget,
      height: AppDimensions.minTouchTarget,
    ),
    icon: Container(
      width: AppDimensions.agdTtStepButton,
      height: AppDimensions.agdTtStepButton,
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
      ),
      child: Icon(
        icon,
        size: AppDimensions.agdTtStepIcon,
        color: AppColors.bleuProfond,
      ),
    ),
  );
}
