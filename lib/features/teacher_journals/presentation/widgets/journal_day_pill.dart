import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le carré d'une journée : plein, pâle, ou pointillé si elle est à venir.
class JournalDaySquare extends StatelessWidget {
  final TeacherJournalDay day;
  final double? width;
  final double height;
  final BorderRadius radius;
  final Widget child;

  const JournalDaySquare({
    super.key,
    required this.day,
    required this.height,
    required this.child,
    this.width,
    this.radius = AppRadius.brMd,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: day.state == JournalDayState.upcoming
        ? DashedRRectPainter(
            color: AppColors.textMuted,
            borderRadius: radius,
            strokeWidth: 1,
            dash: AppSpacing.xs,
            gap: AppSpacing.xs,
          )
        : null,
    child: Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: TeacherJournalLabels.look(day).fill,
        borderRadius: radius,
      ),
      child: child,
    ),
  );
}

/// La semaine d'un enseignant en pastilles, une par jour.
class JournalWeekPills extends StatelessWidget {
  final List<TeacherJournalDay> days;

  /// Ouvre le journal à ce jour.
  final ValueChanged<TeacherJournalDay> onOpen;

  const JournalWeekPills(this.days, {super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [for (final day in days) Expanded(child: _pill(context, day))],
  );

  Widget _pill(BuildContext context, TeacherJournalDay day) {
    final look = TeacherJournalLabels.look(day);
    final spoken = TeacherJournalLabels.spoken(context, day);
    final style = AppTypography.labelSmall.copyWith(color: look.ink);
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        label: spoken,
        button: day.state != JournalDayState.none,
        onTap: day.state == JournalDayState.none ? null : () => onOpen(day),
        excludeSemantics: true,
        child: InkWell(
          onTap: day.state == JournalDayState.none ? null : () => onOpen(day),
          borderRadius: AppRadius.brMd,
          child: JournalDaySquare(
            day: day,
            height: AppDimensions.tjnPill,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    TimetableDates.weekday(context, day.date)[0],
                    style: style.copyWith(fontWeight: FontWeight.w700),
                  ),
                  switch (day.state) {
                    JournalDayState.none => const SizedBox.shrink(),
                    JournalDayState.upcoming => Text(
                      '${day.expected}',
                      style: style,
                    ),
                    _ => Icon(
                      look.icon,
                      size: AppDimensions.crsMetaIcon,
                      color: look.ink,
                    ),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ce que disent les couleurs des pastilles.
class JournalDayLegend extends StatelessWidget {
  const JournalDayLegend({super.key});

  static const _states = [
    JournalDayState.visaed,
    JournalDayState.complete,
    JournalDayState.incomplete,
    JournalDayState.today,
    JournalDayState.upcoming,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        for (final state in _states)
          _entry(l10n, TeacherJournalDay(date: DateTime(0), state: state)),
      ],
    );
  }

  Widget _entry(AppLocalizations l10n, TeacherJournalDay day) {
    final look = TeacherJournalLabels.look(day);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.tight,
      children: [
        JournalDaySquare(
          day: day,
          width: AppDimensions.opgCheck,
          height: AppDimensions.opgCheck,
          radius: AppRadius.brSm,
          child: day.state == JournalDayState.upcoming
              ? const SizedBox.shrink()
              : Icon(
                  look.icon,
                  size: AppDimensions.crsMetaIcon,
                  color: look.ink,
                ),
        ),
        Flexible(
          child: Text(
            TeacherJournalLabels.state(l10n, day),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
