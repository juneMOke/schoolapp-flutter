import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/journal_year_gate.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_popin.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/sheet/journal_sheet.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/states/journal_states.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_actions.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lessons_panel.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_week_hero.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/review/journal_review_parts.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Cours ▸ Mon journal, côté professeur : la semaine, les séances du jour, et
/// la fenêtre d'une séance. L'adresse retient le jour, la vue et la séance.
class JournalPage extends StatefulWidget {
  /// `false` : le journal se lit seulement.
  final bool editable;

  const JournalPage({super.key, required this.editable});

  static const dayParam = CoursNavigation.dayParam;
  static const viewParam = 'vue';
  static const seanceParam = CoursNavigation.seanceParam;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  bool _open = false;
  String? _filling;

  JournalWeekCubit get _cubit => context.read<JournalWeekCubit>();

  void _follow(Map<String, String?> values) {
    final day = CalendarDays.tryParse(values[JournalPage.dayParam]);
    day == null ? _cubit.goToday() : _cubit.select(day);
    _cubit
      ..setMode(
        values[JournalPage.viewParam] == JournalViewMode.cahier.name
            ? JournalViewMode.cahier
            : JournalViewMode.seances,
      )
      ..openSeance(values[JournalPage.seanceParam]);
  }

  /// La fenêtre s'ouvre dès que la séance demandée est lisible.
  Future<void> _showSeance() async {
    if (_open) return;
    _open = true;
    final cubit = _cubit;
    final review = context.read<JournalReviewCubit>();
    await showKubaPopin<void>(
      context,
      MultiBlocProvider(
        providers: [
          BlocProvider<JournalWeekCubit>.value(value: cubit),
          BlocProvider<JournalReviewCubit>.value(value: review),
        ],
        child: JournalSeancePopin(editable: widget.editable),
      ),
    );
    _open = false;
    if (!cubit.isClosed) cubit.openSeance(null);
  }

  Future<void> _fill(JournalLine line) async {
    if (_filling != null) return;
    final l10n = AppLocalizations.of(context)!;
    final id = line.idOn(_cubit.state.selected);
    setState(() => _filling = id);
    final chapter = await _cubit.fill(line);
    if (!mounted) return;
    setState(() => _filling = null);
    if (chapter == null) {
      AppSnackBar.showError(context, l10n.crsJnFillFailed);
      return;
    }
    final cubit = _cubit;
    AppSnackBar.showSuccess(
      context,
      l10n.crsJnFilled(JournalTexts.start(l10n, line), chapter),
      actionLabel: l10n.crsJnUndo,
      onAction: () => unawaited(cubit.undoFill(id)),
      duration: AppMotion.crsJnUndo,
      persist: false,
    );
  }

  JournalLessonCalls _calls(JournalLine line) {
    final day = _cubit.state.selected;
    final id = line.idOn(day);
    final editable =
        widget.editable &&
        !context.read<JournalReviewCubit>().state.locks(line, day);
    return JournalLessonCalls(
      onSee: () => _cubit.openSeance(id),
      onWrite: editable
          ? () => _cubit.openSeance(id, window: JournalWindowMode.write)
          : null,
      onFill: editable && line.planned != null
          ? () => unawaited(_fill(line))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<JournalWeekCubit, JournalWeekState>(
        listenWhen: (prev, curr) =>
            (prev.seance == null) && (curr.seance != null) ||
            prev.saving && !curr.saving,
        listener: (context, state) {
          // Une séance remplie sort du rappel.
          if (!state.saving) {
            unawaited(context.read<JournalReviewCubit>().refresh());
          }
          if (state.seance != null) unawaited(_showSeance());
        },
        builder: (context, state) =>
            BlocBuilder<JournalReviewCubit, JournalReview>(
              builder: (context, review) => LocationParamsSync(
                current: {
                  JournalPage.dayParam: state.selected == state.home
                      ? null
                      : CalendarDays.format(state.selected),
                  JournalPage.viewParam: state.mode == JournalViewMode.cahier
                      ? state.mode.name
                      : null,
                  JournalPage.seanceParam: state.seanceId,
                },
                onLocation: _follow,
                child: AppPageBackground(
                  width: PageContentWidth.wide,
                  child: PageActionShortcut(
                    action: PageAction.refresh,
                    onInvoke: () => unawaited(_cubit.refresh()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        JournalWeekHero(
                          state: state,
                          cubit: _cubit,
                          editable: widget.editable,
                          review: review,
                        ),
                        JournalYearGate(
                          onReady: (year) => unawaited(_cubit.start(year)),
                          child: _body(context, state, review),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      );

  Widget _body(
    BuildContext context,
    JournalWeekState state,
    JournalReview review,
  ) => switch (state.status) {
    JournalWeekStatus.loading => const _Loading(),
    JournalWeekStatus.failure => JournalFailureView(
      failure: state.failure!,
      onRetry: () => unawaited(_cubit.refresh()),
    ),
    JournalWeekStatus.ready => _Day(
      state: state,
      review: review,
      pending: widget.editable ? review.pending(_cubit.rule) : null,
      editable: widget.editable,
      filling: _filling,
      callsOf: _calls,
      onDay: _cubit.select,
    ),
  };
}

class _Day extends StatefulWidget {
  final JournalWeekState state;
  final JournalReview review;
  final (ReviewReminder, List<RemindedSession>)? pending;
  final bool editable;
  final String? filling;
  final JournalLessonCalls Function(JournalLine line) callsOf;
  final ValueChanged<DateTime> onDay;

  const _Day({
    required this.state,
    required this.review,
    required this.pending,
    required this.editable,
    required this.filling,
    required this.callsOf,
    required this.onDay,
  });

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  bool _forward = true;

  /// Les séances arrivent du côté du jour choisi.
  @override
  void didUpdateWidget(_Day old) {
    super.didUpdateWidget(old);
    final before = old.state.selected;
    if (before != widget.state.selected) {
      _forward = widget.state.selected.isAfter(before);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final day = state.day!;
    if (!state.week!.hasCourses) {
      return EteeloEmptyResult(
        label: l10n.crsJnNoCourseTitle,
        description: l10n.crsJnNoCourseHint,
        medallionIcon: Icons.menu_book_outlined,
        fullWidthCard: true,
      );
    }
    final closedBy = state.closedOn(state.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.editable)
          OnlineOnly(
            builder: (context, online) => online
                ? const SizedBox.shrink()
                : EteeloNotice.warning(l10n.crsJnOffline),
          ),
        // E13 : le calendrier dit « Pas de cours » sans rien retirer — une
        // séance de rattrapage se tient quand même.
        if (closedBy.isNotEmpty)
          EteeloNotice.warning(
            l10n.journalClosedDay(
              l10n.classTimetablePeriodKind(closedBy.first.nature.wire),
              {for (final e in closedBy) e.title}.join(', '),
            ),
          ),
        JournalReviewNotices(
          review: widget.review,
          pending: widget.pending,
          selected: state.selected,
          onDay: widget.onDay,
        ),
        if (widget.review.onDay(state.selected) case final remarks
            when remarks.isNotEmpty) ...[
          ResultsPanel(
            key: ValueKey(('remarks', state.selected)),
            icon: Icons.chat_bubble_outline_rounded,
            tone: AppColors.warningInk,
            toneSoft: AppColors.crsTodoSoft,
            title: l10n.tjnDayRemarks,
            child: JournalRemarkList(
              remarks: remarks,
              editable: widget.editable,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        EtStepSwitcher(
          stepKey: ValueKey((state.selected, state.mode)),
          forward: _forward,
          child: _lessons(context, day),
        ),
      ],
    );
  }

  Widget _lessons(BuildContext context, JournalDay day) {
    if (day.isEmpty) {
      return JournalEmptyDay(
        date: day.date,
        nextCourseDay: day.nextCourseDay,
        onOpenDay: widget.onDay,
      );
    }
    // Le Cahier ne tient pas au téléphone : les séances le remplacent.
    if (widget.state.mode == JournalViewMode.cahier &&
        !JournalWeekHero.isNarrow(context)) {
      return JournalSheet(
        lines: day.lines,
        onOpen: (line) => widget.callsOf(line).onSee(),
      );
    }
    return JournalLessonsPanel(
      state: widget.state,
      day: day,
      review: widget.review,
      filling: widget.filling,
      callsOf: widget.callsOf,
    );
  }
}

/// Le bandeau est déjà là : les séances arrivent.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      for (var i = 0; i < 3; i++)
        const EteeloSkeletonBox(
          height: AppDimensions.crsTileHero + AppSpacing.xl,
          borderRadius: AppRadius.brLg,
        ),
    ],
  );
}
