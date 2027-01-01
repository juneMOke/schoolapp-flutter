import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_switch.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_banner_stepper.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_day_tile.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_save_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';

/// Le bandeau de Mon journal : la page du cahier, le jour, son avancement, ce
/// que devient la saisie, et les six jours de la semaine.
class JournalWeekHero extends StatelessWidget {
  final JournalWeekState state;
  final JournalWeekCubit cubit;
  final bool editable;
  final JournalReview review;

  const JournalWeekHero({
    super.key,
    required this.state,
    required this.cubit,
    required this.editable,
    this.review = JournalReview.empty,
  });

  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.dialogCompactMax;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = isNarrow(context);
    final day = state.day;
    final date = TimetableDates.weekdayDay(context, state.selected);
    // Six jours et deux flèches sur une ligne : au-dessous, des jours serrés.
    final tight =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(
          context,
        ).scale(AppBreakpoints.journalDaysFullMin);
    final away = state.selected != state.home;
    return CoursHero(
      eyebrow: day?.pageNumber == null
          ? l10n.crsJnTitle
          : l10n.crsJnPage(day!.pageNumber!),
      title: '${date[0].toUpperCase()}${date.substring(1)}',
      meta: [
        if (day != null && !day.isEmpty) _progress(l10n, day),
        if (review.visas[state.selected] case final visa?)
          CoursHeroMeta(
            Icons.approval_outlined,
            l10n.crsRvSigned(
              visa.by ?? l10n.crsRvManagement,
              TeacherJournalLabels.moment(context, visa.at),
            ),
          ),
        if (day != null && editable) JournalSaveState(state: state),
      ],
      action: narrow
          ? null
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (away)
                  OutlinedButton.icon(
                    onPressed: cubit.goToday,
                    icon: const Icon(
                      Icons.event_available_outlined,
                      size: AppDimensions.agendaActionIcon,
                    ),
                    label: Text(l10n.agdTtToday),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.kubaBannerOn,
                      backgroundColor: AppColors.calendarBannerVeil,
                      side: const BorderSide(
                        color: AppColors.calendarBannerVeilBorder,
                      ),
                      shape: const StadiumBorder(),
                      textStyle: AppTypography.resultsBannerControl,
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
                ResultsBannerSwitch<JournalViewMode>(
                  semanticsLabel: l10n.crsJnViews,
                  selected: state.mode,
                  onSelected: cubit.setMode,
                  options: [
                    (
                      value: JournalViewMode.seances,
                      label: l10n.crsJnViewLessons,
                      icon: Icons.format_list_bulleted_rounded,
                    ),
                    (
                      value: JournalViewMode.cahier,
                      label: l10n.crsJnViewBook,
                      icon: Icons.menu_book_outlined,
                    ),
                  ],
                ),
              ],
            ),
      blocks: [
        if (state.week case final week?)
          if (narrow) ...[
            Row(
              spacing: AppSpacing.xs,
              children: [
                for (final d in week.days) Expanded(child: _tile(d, true)),
              ],
            ),
            CoursBannerStepper(
              expand: true,
              label: _weekLabel(l10n),
              previousTooltip: l10n.classTimetablePreviousWeek,
              nextTooltip: l10n.classTimetableNextWeek,
              onPrevious: cubit.canGoBack ? () => cubit.shiftWeek(-1) : null,
              onNext: cubit.canGoForward ? () => cubit.shiftWeek(1) : null,
              home: away ? (l10n.agdTtToday, cubit.goToday) : null,
            ),
          ] else
            IntrinsicHeight(
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  CoursBannerArrow(
                    Icons.chevron_left_rounded,
                    l10n.classTimetablePreviousWeek,
                    cubit.canGoBack ? () => cubit.shiftWeek(-1) : null,
                  ),
                  for (final d in week.days)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [Expanded(child: _tile(d, tight))],
                      ),
                    ),
                  CoursBannerArrow(
                    Icons.chevron_right_rounded,
                    l10n.classTimetableNextWeek,
                    cubit.canGoForward ? () => cubit.shiftWeek(1) : null,
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _tile(JournalDay day, bool narrow) => JournalDayTile(
    day: day,
    closed: state.closedOn(day.date).isNotEmpty,
    selected: day.date == state.selected,
    narrow: narrow,
    unread: review.hasUnread(day.date),
    onTap: () => cubit.select(day.date),
  );

  Widget _progress(AppLocalizations l10n, JournalDay day) {
    final color = day.isComplete ? AppColors.crsJnDoneOnDark : AppColors.orDoux;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          SizedBox(
            width: AppDimensions.crsJnHeroGauge,
            child: ResultsGauge(
              percent: day.filledCount * 100 / day.lines.length,
              color: color,
              track: AppColors.calendarBannerVeil,
              height: AppDimensions.crsGauge,
            ),
          ),
          Flexible(
            child: Text(
              day.isComplete
                  ? l10n.crsJnDayComplete
                  : l10n.crsJnDone(day.filledCount, day.lines.length),
              style: AppTypography.resultsBannerText.copyWith(
                color: day.isComplete ? color : AppColors.kubaBannerOn,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _weekLabel(AppLocalizations l10n) => switch (state.weeksAway) {
    0 => l10n.classTimetableThisWeek,
    > 0 => l10n.agdTtWeeksAhead(state.weeksAway),
    _ => l10n.agdTtWeeksAgo(-state.weeksAway),
  };
}
