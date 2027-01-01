import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_state.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_actions.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/review/journal_review_parts.dart';

/// Les séances du jour : un tableau, ou des cartes faute de place.
class JournalLessonsPanel extends StatelessWidget {
  final JournalWeekState state;
  final JournalDay day;
  final JournalReview review;

  /// La séance qui se remplit d'un geste en ce moment.
  final String? filling;
  final JournalLessonCalls Function(JournalLine line) callsOf;

  const JournalLessonsPanel({
    super.key,
    required this.state,
    required this.day,
    required this.callsOf,
    this.filling,
    this.review = JournalReview.empty,
  });

  static const List<double?> _widths = [
    AppDimensions.crsJnColHour,
    null,
    null,
    AppDimensions.crsJnColFill,
    AppDimensions.crsJnColActions,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = day.lines.where((l) => !l.isFilled);
    final due = open.where((l) => l.isDue(state.selected, state.now)).length;
    return ResultsPanel(
      icon: Icons.menu_book_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.crsJnLessonsTitle,
      subtitle: l10n.crsJnLessonsCount(
        day.lines.length,
        open.isEmpty
            ? l10n.crsJnRestNone
            : due > 0
            ? l10n.crsJnRestFill(due)
            : l10n.crsJnRestPrepare(open.length),
      ),
      child: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth < AppDimensions.crsTableMin ? _cards() : _table(l10n),
      ),
    );
  }

  Widget _table(AppLocalizations l10n) => EteeloColumnTable(
    minWidth: AppDimensions.crsTableMin,
    tone: kCoursTableTone,
    headerPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    widths: _widths,
    headers: [
      l10n.crsJnColHour,
      l10n.crsJnColClass,
      l10n.crsJnColLesson,
      l10n.crsJnColFill,
      l10n.crsJnColActions,
    ],
    endAligned: {_widths.length - 1},
    rowCount: day.lines.length,
    row: (context, i) {
      final line = day.lines[i];
      final calls = callsOf(line);
      final filled = _filled(line);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (line.breakBefore case final pause?)
            JournalBreakLine(pause: pause),
          EteeloColumnTableRow(
            widths: _widths,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            accent: identical(line, state.focus) ? AppColors.orDoux : null,
            hoverAccent: JournalTexts.tone(line),
            hoverBackground: AppColors.crsStat,
            focusOutline: AppColors.orDoux,
            flash: filled == null ? null : AppColors.gestureOkSoft,
            flashTrigger: filled,
            onTap: calls.onSee,
            cells: [
              JournalHour(line: line, date: state.selected, now: state.now),
              _lead(line),
              _lesson(line),
              _fill(line),
              _actions(line, calls),
            ],
          ),
        ],
      );
    },
  );

  Widget _cards() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      for (final (i, line) in day.lines.indexed) ...[
        if (line.breakBefore case final pause?) JournalBreakLine(pause: pause),
        EtRiseIn(
          delay: AppMotion.stagger * i.clamp(0, 8),
          offset: const Offset(0, AppSpacing.md),
          child: EtFlash(
            flashId: _filled(line),
            tone: EtTone.ok,
            borderRadius: AppRadius.brLg,
            child: _card(line),
          ),
        ),
      ],
    ],
  );

  Widget _card(JournalLine line) {
    final calls = callsOf(line);
    return Material(
      color: AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(
          color: identical(line, state.focus)
              ? AppColors.orDoux
              : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: calls.onSee,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: _lead(line)),
                  JournalHour(
                    line: line,
                    date: state.selected,
                    now: state.now,
                    end: true,
                  ),
                ],
              ),
              _lesson(line),
              _fill(line),
              _actions(line, calls, expand: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lesson(JournalLine line) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      JournalLessonText(line: line),
      JournalReviewPills(line: line, day: state.selected, review: review),
    ],
  );

  Widget _lead(JournalLine line) => SuiviLead(
    tile: CoursClassTile(
      className: line.classroomLabel,
      toneIndex: line.classRank,
    ),
    title: line.subjectLabel,
    subtitle: JournalTexts.classAndRoom(line),
  );

  static Widget _fill(JournalLine line) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.tight,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      JournalFillPill(status: line.status),
      JournalFillMeter(count: line.entry?.fields.filledCount ?? 0),
    ],
  );

  Widget _actions(
    JournalLine line,
    JournalLessonCalls calls, {
    bool expand = false,
  }) => JournalLessonActions(
    line: line,
    due: line.isDue(state.selected, state.now),
    busy: filling == line.idOn(state.selected),
    calls: calls,
    expand: expand,
  );

  /// Le remplissage à faire briller ; `null` pour les autres séances.
  (String, int)? _filled(JournalLine line) =>
      state.filled?.$1 == line.entry?.id ? state.filled : null;
}
