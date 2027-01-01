import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_banner_stepper.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un enseignant : sa semaine, et ses jours à choisir.
class TeacherSheetHero extends StatelessWidget {
  final TeacherJournalsCubit cubit;

  /// Nul : la fiche n'est pas encore là.
  final TeacherJournalSheet? sheet;
  final DateTime? selected;

  const TeacherSheetHero({
    super.key,
    required this.cubit,
    required this.sheet,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = sheet?.teacher;
    final narrow = AgendaHero.isNarrow(context);
    final ago = cubit.weeksAgo;
    return CoursHero(
      back: (l10n.tjnBack, cubit.closeTeacher),
      leading: teacher == null
          ? null
          : TeacherAvatar(teacher, size: AppDimensions.crsTileHero),
      eyebrow: teacher == null
          ? l10n.tjnEyebrow
          : TeacherJournalLabels.subjects(l10n, teacher),
      title: teacher == null
          ? TimetableDates.week(context, cubit.shownMonday)
          : TeacherJournalLabels.name(l10n, teacher),
      meta: [
        if (teacher != null) ...[
          CoursHeroMeta(
            Icons.calendar_today_outlined,
            TimetableDates.week(context, cubit.shownMonday),
          ),
          if (teacher.due > 0)
            CoursHeroMeta(
              Icons.menu_book_outlined,
              l10n.tjnFilled(teacher.filled, teacher.due),
            ),
        ],
      ],
      action: LayoutBuilder(
        builder: (context, box) => CoursBannerStepper(
          expand: narrow && box.hasBoundedWidth,
          label: ago == 0
              ? l10n.classTimetableThisWeek
              : l10n.agdTtWeeksAgo(ago),
          previousTooltip: l10n.classTimetablePreviousWeek,
          nextTooltip: l10n.classTimetableNextWeek,
          onPrevious: cubit.canGoBack ? () => cubit.shiftWeek(-1) : null,
          onNext: cubit.canGoForward ? () => cubit.shiftWeek(1) : null,
          home: ago == 0 ? null : (l10n.classTimetableThisWeek, cubit.goToday),
        ),
      ),
      blocks: [
        if (sheet case final sheet?)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: narrow ? AppSpacing.xs : AppSpacing.sm,
              children: [
                for (final d in sheet.days)
                  Expanded(child: _day(context, l10n, d.day)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _day(
    BuildContext context,
    AppLocalizations l10n,
    TeacherJournalDay day,
  ) {
    final tight =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(
          context,
        ).scale(AppBreakpoints.journalDaysFullMin);
    final none = day.state == JournalDayState.none;
    final weekday = TimetableDates.weekday(context, day.date).substring(0, 3);
    final icon = switch (day.state) {
      JournalDayState.none || JournalDayState.upcoming => null,
      _ => TeacherJournalLabels.look(day).icon,
    };
    return CoursHeroChoice(
      selected: day.date == selected,
      dashed: none || day.state == JournalDayState.upcoming,
      onTap: () => cubit.showDay(day.date),
      semantics: TeacherJournalLabels.spoken(context, day),
      builder: (context, ink, muted) {
        final head = [
          Text(weekday, style: AppTypography.labelSmall.copyWith(color: muted)),
          Text(
            '${day.date.day}',
            style: AppTypography.titleSmall.copyWith(color: ink),
          ),
        ];
        final mark = icon == null
            ? const SizedBox(height: AppDimensions.crsMetaIcon)
            : Icon(icon, size: AppDimensions.crsMetaIcon, color: ink);
        if (tight) {
          return Column(
            children: [
              for (final text in head)
                FittedBox(fit: BoxFit.scaleDown, child: text),
              mark,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.tight,
              children: [...head, const Spacer(), mark],
            ),
            Text(switch (day.state) {
              JournalDayState.none => l10n.tjnDayNone,
              JournalDayState.upcoming => l10n.tjnSessions(day.expected),
              JournalDayState.visaed => l10n.tjnDaySigned,
              _ => l10n.tjnFilledOf(day.filled, day.expected),
            }, style: AppTypography.labelSmall.copyWith(color: muted)),
          ],
        );
      },
    );
  }
}
