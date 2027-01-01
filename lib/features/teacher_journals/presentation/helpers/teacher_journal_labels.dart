import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et les couleurs d'une journée de journal.
abstract final class TeacherJournalLabels {
  /// Ses premières matières ; au primaire, un enseignant en a trente.
  static String subjects(AppLocalizations l10n, TeacherJournal teacher) {
    const shown = 3;
    final all = teacher.subjects;
    final text = all.take(shown).join(' · ');
    return all.length > shown
        ? l10n.tjnSubjectsMore(text, all.length - shown)
        : text;
  }

  static String name(AppLocalizations l10n, TeacherJournal teacher) =>
      l10n.tjnCivility(teacher.sex ?? '', teacher.name);

  /// Pourquoi un geste n'a pas abouti.
  static String failure(AppLocalizations l10n, Failure failure) {
    final code = failure is ApiErrorDetails ? failure.detailCode : null;
    return switch (code) {
      'JOURNAL_DAY_NOT_OVER' => l10n.tjnErrNotOver,
      'JOURNAL_DAY_EMPTY' => l10n.tjnErrEmpty,
      'JOURNAL_WEEK_OUT_OF_RANGE' => l10n.tjnErrTooOld,
      _ when failure is StorageFailure => l10n.crsJnNotSaved,
      _ => switch (CourseErrorType.of(failure)) {
        CourseErrorType.network => l10n.tjnErrOffline,
        CourseErrorType.forbidden => l10n.opgErrForbidden,
        _ => l10n.tjnErrServer,
      },
    };
  }

  /// « Lundi 8 juin ».
  static String day(BuildContext context, DateTime date) {
    final text = TimetableDates.weekdayDay(context, date);
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// Le jour d'école d'un geste : « 9 juin ».
  static String moment(BuildContext context, DateTime at) =>
      TimetableDates.day(context, SchoolTime.today(at));

  /// « Mar 11:10, Mathématiques 8e A », ou le jour entier, [full].
  static String session(
    BuildContext context,
    MissingSession session, {
    bool full = false,
  }) {
    final weekday = full
        ? day(context, session.date)
        : TimetableDates.weekday(context, session.date).substring(0, 3);
    return [
      [weekday, ?session.start].join(full ? ', ' : ' '),
      [session.subject, session.className].where((s) => s.isNotEmpty).join(' '),
    ].where((s) => s.isNotEmpty).join(', ');
  }

  static String state(AppLocalizations l10n, TeacherJournalDay day) =>
      switch (day.state) {
        JournalDayState.none => l10n.tjnDayNone,
        JournalDayState.upcoming => l10n.tjnDayUpcoming,
        JournalDayState.today => l10n.tjnDayToday,
        JournalDayState.incomplete => l10n.tjnDayIncomplete,
        JournalDayState.complete => l10n.tjnDayComplete,
        JournalDayState.visaed when day.changedSinceVisa => l10n.tjnDayChanged,
        JournalDayState.visaed => l10n.tjnDaySigned,
      };

  /// « Lundi 8 juin : complète, à viser, 2 sur 2 séances ».
  static String spoken(BuildContext context, TeacherJournalDay day) {
    final l10n = AppLocalizations.of(context)!;
    return l10n.tjnDaySpoken(
      TeacherJournalLabels.day(context, day.date),
      [
        state(l10n, day),
        if (day.expected > 0) l10n.tjnFilledShort(day.filled, day.expected),
      ].join(', '),
    );
  }

  static ({Color fill, Color ink, IconData icon}) look(TeacherJournalDay day) =>
      switch (day.state) {
        JournalDayState.visaed => (
          fill: AppColors.vertSavane,
          ink: AppColors.textOnDark,
          icon: day.changedSinceVisa
              ? Icons.sync_problem_rounded
              : Icons.approval_rounded,
        ),
        JournalDayState.complete => (
          fill: AppColors.crsDoneSoft,
          ink: AppColors.vertSavane,
          icon: Icons.check_rounded,
        ),
        JournalDayState.incomplete => (
          fill: AppColors.crsLowSoft,
          ink: AppColors.error,
          icon: Icons.error_outline_rounded,
        ),
        JournalDayState.today => (
          fill: AppColors.crsTodoSoft,
          ink: AppColors.warningInk,
          icon: Icons.schedule_rounded,
        ),
        JournalDayState.upcoming || JournalDayState.none => (
          fill: Colors.transparent,
          ink: AppColors.textSecondary,
          icon: Icons.calendar_today_outlined,
        ),
      };
}
