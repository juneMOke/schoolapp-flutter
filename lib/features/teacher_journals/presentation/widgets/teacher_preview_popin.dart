import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/journal_day_pill.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un enseignant : ce qui manque, puis sa semaine jour par jour.
class TeacherPreviewPopin extends StatefulWidget {
  final List<TeacherJournal> teachers;
  final int index;
  final ValueChanged<TeacherJournal> onOpen;

  const TeacherPreviewPopin({
    super.key,
    required this.teachers,
    required this.index,
    required this.onOpen,
  });

  @override
  State<TeacherPreviewPopin> createState() => _TeacherPreviewPopinState();
}

class _TeacherPreviewPopinState extends State<TeacherPreviewPopin> {
  late int _index = widget.index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = widget.teachers[_index];
    final toSign = teacher.toSign.length;
    final days = [
      for (final d in teacher.days)
        if (d.state != JournalDayState.none) d,
    ];
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: TeacherAvatar(teacher, size: AppDimensions.crsTileHero),
      overtitle: TeacherJournalLabels.subjects(l10n, teacher),
      title: TeacherJournalLabels.name(l10n, teacher),
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.menu_book_outlined,
              teacher.due == 0
                  ? l10n.tjnNothingDue
                  : l10n.tjnFilled(teacher.filled, teacher.due),
            ),
            if (toSign > 0)
              CoursHeroMeta(
                Icons.approval_outlined,
                l10n.tjnDaysToSign(toSign),
              ),
            if (teacher.lateCourses > 0)
              CoursHeroMeta(
                Icons.history_rounded,
                l10n.tjnLateCourses(teacher.lateCourses),
              ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (teacher.missing.isNotEmpty) _missing(l10n, teacher),
          for (final day in days) KubaPopinCard(child: _day(l10n, day)),
          if (days.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                l10n.tjnNoClassThisWeek,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium,
              ),
            ),
        ],
      ),
      foot: PopinPager(
        index: _index,
        count: widget.teachers.length,
        onIndex: (i) => setState(() => _index = i),
        previousTooltip: l10n.tjnPreviousTeacher,
        nextTooltip: l10n.tjnNextTeacher,
        label: l10n.tjnOpenJournal,
        icon: Icons.menu_book_outlined,
        onOpen: () {
          Navigator.of(context).pop();
          widget.onOpen(teacher);
        },
      ),
    );
  }

  Widget _missing(AppLocalizations l10n, TeacherJournal teacher) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.crsLowSoft,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          l10n.tjnPastMissing(teacher.missing.length),
          style: AppTypography.titleSmall.copyWith(color: AppColors.error),
        ),
        for (final session in teacher.missing)
          Text(
            TeacherJournalLabels.session(context, session),
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        if (teacher.reminder case final reminder?)
          Text(
            l10n.tjnReminded(TeacherJournalLabels.moment(context, reminder.at)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.warningInk,
            ),
          ),
      ],
    ),
  );

  Widget _day(AppLocalizations l10n, TeacherJournalDay day) {
    final look = TeacherJournalLabels.look(day);
    final visa = day.visa;
    return SuiviLead(
      tile: ExcludeSemantics(
        child: JournalDaySquare(
          day: day,
          width: AppDimensions.crsTile,
          height: AppDimensions.crsTile,
          child: Icon(
            look.icon,
            size: AppDimensions.agendaActionIcon,
            color: look.ink,
          ),
        ),
      ),
      title: TeacherJournalLabels.day(context, day.date),
      subtitle: [
        TeacherJournalLabels.state(l10n, day),
        day.state == JournalDayState.upcoming
            ? l10n.tjnPlanned(day.expected)
            : l10n.tjnFilledShort(day.filled, day.expected),
        if (visa != null)
          l10n.tjnSignedBy(
            visa.by ?? '—',
            TeacherJournalLabels.moment(context, visa.at),
          ),
      ].join(' · '),
    );
  }
}
