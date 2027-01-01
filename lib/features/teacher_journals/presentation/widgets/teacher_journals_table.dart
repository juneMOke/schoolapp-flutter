import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/journal_day_pill.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Tous les enseignants : la semaine de chacun, jour par jour.
class TeacherJournalsTable extends StatelessWidget {
  final List<TeacherJournal> teachers;
  final ValueChanged<int> onOpen;

  const TeacherJournalsTable({
    super.key,
    required this.teachers,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final lead = AppDimensions.opgLeadMin * scale;
      final filled = AppDimensions.tjnColFilled * scale;
      final programme = AppDimensions.tjnColProgramme * scale;
      const fixed =
          AppDimensions.tjnColWeek +
          AppDimensions.opgColEye +
          AppSpacing.lg * 2;
      final full = box.maxWidth >= lead + fixed + programme + filled;
      return SuiviTable(
        minWidth: lead + fixed + programme + (full ? filled : 0),
        widths: [
          null,
          AppDimensions.tjnColWeek,
          if (full) filled,
          programme,
          AppDimensions.opgColEye,
        ],
        headers: [
          l10n.tjnColTeacher,
          l10n.tjnColWeek,
          if (full) l10n.tjnColFilled,
          l10n.tjnColProgramme,
          '',
        ],
        count: teachers.length,
        onOpen: onOpen,
        cells: (context, i) => [
          _gap(TeacherLead(teachers[i])),
          _gap(JournalWeekPills(teachers[i].days)),
          if (full) _gap(TeacherFilled(teachers[i])),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TeacherProgramme(teachers[i]),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloRowEyeButton(
              tooltip: l10n.tjnPreview(
                TeacherJournalLabels.name(l10n, teachers[i]),
              ),
              onPressed: () => onOpen(i),
            ),
          ),
        ],
        card: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            TeacherLead(teachers[i]),
            JournalWeekPills(teachers[i].days),
            TeacherFilled(teachers[i]),
            if (teachers[i].lateCourses > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TeacherProgramme(teachers[i]),
              ),
          ],
        ),
      );
    },
  );

  static Widget _gap(Widget child) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
    child: child,
  );
}
