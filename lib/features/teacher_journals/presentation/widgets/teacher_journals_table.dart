import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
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
  final ValueChanged<int> onPreview;
  final void Function(TeacherJournal teacher, [DateTime? day]) onOpen;

  const TeacherJournalsTable({
    super.key,
    required this.teachers,
    required this.onPreview,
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
      final actions = AppDimensions.opgColActions * scale;
      final fixed = AppDimensions.tjnColWeek + actions + AppSpacing.lg * 2;
      final full = box.maxWidth >= lead + fixed + programme + filled;
      return SuiviTable(
        minWidth: lead + fixed + programme + (full ? filled : 0),
        widths: [
          null,
          AppDimensions.tjnColWeek,
          if (full) filled,
          programme,
          actions,
        ],
        headers: [
          l10n.tjnColTeacher,
          l10n.tjnColWeek,
          if (full) l10n.tjnColFilled,
          l10n.tjnColProgramme,
          l10n.opgColActions,
        ],
        count: teachers.length,
        onOpen: onPreview,
        cells: (context, i) => [
          _gap(TeacherLead(teachers[i])),
          _gap(_pills(teachers[i])),
          if (full) _gap(TeacherFilled(teachers[i])),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TeacherProgramme(teachers[i]),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              Flexible(child: _open(l10n, teachers[i])),
              _eye(l10n, i),
            ],
          ),
        ],
        card: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            TeacherLead(teachers[i]),
            _pills(teachers[i]),
            TeacherFilled(teachers[i]),
            if (teachers[i].lateCourses > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TeacherProgramme(teachers[i]),
              ),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: _open(l10n, teachers[i])),
                _eye(l10n, i),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _pills(TeacherJournal teacher) => JournalWeekPills(
    teacher.days,
    onOpen: (day) => onOpen(teacher, day.date),
  );

  Widget _open(AppLocalizations l10n, TeacherJournal teacher) => KubaButton(
    label: l10n.opgOpen,
    icon: Icons.menu_book_outlined,
    tone: KubaButtonTone.secondary,
    squared: true,
    dense: true,
    onPressed: () => onOpen(teacher),
  );

  Widget _eye(AppLocalizations l10n, int i) => EteeloRowEyeButton(
    tooltip: l10n.tjnPreview(TeacherJournalLabels.name(l10n, teachers[i])),
    onPressed: () => onPreview(i),
  );

  static Widget _gap(Widget child) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
    child: child,
  );
}
