import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/sheet/journal_sheet.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/sheet_line_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les séances du jour, en liste ou comme dans le cahier.
class SheetLessonsPanel extends StatefulWidget {
  final SheetDay day;
  final ValueChanged<int> onOpen;

  /// Relancer l'enseignant ; nul : rien ne manque, ou déjà fait.
  final VoidCallback? onRemind;

  const SheetLessonsPanel({
    super.key,
    required this.day,
    required this.onOpen,
    required this.onRemind,
  });

  @override
  State<SheetLessonsPanel> createState() => _SheetLessonsPanelState();
}

class _SheetLessonsPanelState extends State<SheetLessonsPanel> {
  bool _book = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final SheetDay(:day, :lines) = widget.day;
    final roomy =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.journalBookMin;
    final book = _book && roomy;
    return ResultsPanel(
      icon: Icons.menu_book_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: TeacherJournalLabels.day(context, day.date),
      subtitle: switch (day.state) {
        JournalDayState.none => l10n.tjnDayNone,
        JournalDayState.upcoming => l10n.tjnPlanned(day.expected),
        _ => l10n.tjnFilled(day.filled, day.expected),
      },
      action: widget.onRemind == null && !(roomy && lines.isNotEmpty)
          ? null
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (roomy && lines.isNotEmpty)
                  KubaButton(
                    label: book ? l10n.tjnSeeList : l10n.tjnSeeBook,
                    icon: book
                        ? Icons.format_list_bulleted_rounded
                        : Icons.menu_book_outlined,
                    tone: KubaButtonTone.outline,
                    squared: true,
                    dense: true,
                    onPressed: () => setState(() => _book = !book),
                  ),
                if (widget.onRemind case final onRemind?)
                  KubaButton(
                    label: l10n.tjnRemind,
                    icon: Icons.notifications_none_rounded,
                    tone: KubaButtonTone.outline,
                    squared: true,
                    dense: true,
                    onPressed: onRemind,
                  ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (lines.isEmpty)
            ProgrammeEmptyLine(l10n.tjnNoClassThatDay)
          else if (book)
            JournalSheet(
              lines: [for (final l in lines) l.line],
              onOpen: (line) =>
                  widget.onOpen(lines.indexWhere((l) => l.line == line)),
            )
          else
            _list(l10n, lines),
        ],
      ),
    );
  }

  Widget _list(AppLocalizations l10n, List<SheetLine> lines) {
    final now = SchoolTime.wallClock(DateTime.now());
    int remarks(SheetLine l) => widget.day.remarksOn(l.line).length;
    Widget hour(SheetLine l, {bool end = false}) =>
        JournalHour(line: l.line, date: widget.day.date, now: now, end: end);
    Widget lead(SheetLine l) => SuiviLead(
      tile: CoursClassTile(
        className: l.line.classroomLabel,
        toneIndex: l.line.classRank,
      ),
      title: l.line.subjectLabel,
      subtitle: JournalTexts.classAndRoom(l.line),
    );
    return SuiviTable(
      widths: const [
        AppDimensions.crsJnColHour,
        null,
        null,
        AppDimensions.tjnColFill,
        AppDimensions.opgColEye,
      ],
      headers: [
        l10n.crsJnColHour,
        l10n.tjnColCourse,
        l10n.crsJnColLesson,
        l10n.crsJnColFill,
        '',
      ],
      count: lines.length,
      onOpen: widget.onOpen,
      cells: (context, i) => [
        hour(lines[i]),
        lead(lines[i]),
        SheetLessonText(lines[i], remarks: remarks(lines[i])),
        SheetFill(lines[i]),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: EteeloRowEyeButton(
            tooltip: l10n.tjnSeeSession(lines[i].line.subjectLabel),
            onPressed: () => widget.onOpen(i),
          ),
        ),
      ],
      card: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: lead(lines[i])),
              hour(lines[i], end: true),
            ],
          ),
          SheetLessonText(lines[i], remarks: remarks(lines[i])),
          SheetFill(lines[i]),
        ],
      ),
    );
  }
}
