import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_banner_stepper.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_figures.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la semaine, ses séances remplies, et les tuiles qui filtrent.
class TeacherJournalsHero extends StatelessWidget {
  final TeacherJournalsState state;
  final TeacherJournalsCubit cubit;

  const TeacherJournalsHero({
    super.key,
    required this.state,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final week = state.load == JournalsLoad.ready ? state.week : null;
    final narrow = AgendaHero.isNarrow(context);
    final ago = cubit.weeksAgo;
    return CoursHero(
      eyebrow: l10n.tjnEyebrow,
      title: TimetableDates.week(context, cubit.shownMonday),
      meta: [
        if (week != null && week.due > 0)
          CoursHeroMeta(
            Icons.menu_book_outlined,
            l10n.tjnFilled(week.filled, week.due),
          ),
      ],
      // À côté du titre, le bandeau ne borne pas la largeur.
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
        if (week != null && week.teachers.isNotEmpty)
          CoursHeroFigures<JournalsView>(
            semanticsLabel: l10n.tjnViews,
            pairs: true,
            selected: state.view,
            onSelected: cubit.showView,
            figures: [
              (
                value: JournalsView.all,
                icon: Icons.people_outline_rounded,
                label: narrow ? l10n.tjnAllShort : l10n.tjnTeachers,
                count: week.teacherCount,
                detail: null,
              ),
              (
                value: JournalsView.toRemind,
                icon: Icons.notifications_none_rounded,
                label: l10n.tjnToRemind,
                count: week.toRemind,
                detail: l10n.tjnToRemindDetail(week.toRemind),
              ),
              (
                value: JournalsView.toSign,
                icon: Icons.approval_outlined,
                label: l10n.tjnToSign,
                count: week.toSign,
                detail: l10n.tjnToSignDetail(week.toSign),
              ),
              (
                value: JournalsView.replies,
                icon: Icons.chat_bubble_outline_rounded,
                label: l10n.tjnReplies,
                count: week.unreadReplies,
                detail: l10n.tjnRepliesDetail,
              ),
            ],
          ),
      ],
    );
  }
}
