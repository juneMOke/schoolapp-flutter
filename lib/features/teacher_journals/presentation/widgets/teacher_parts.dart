import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class TeacherAvatar extends StatelessWidget {
  final TeacherJournal teacher;
  final double size;

  const TeacherAvatar(
    this.teacher, {
    super.key,
    this.size = AppDimensions.crsTile,
  });

  @override
  Widget build(BuildContext context) {
    final words = teacher.name.split(RegExp(r'\s+'));
    return PersonAvatar(
      firstName: words.first,
      lastName: words.length > 1 ? words.last : '',
      personId: teacher.teacherId,
      size: size,
    );
  }
}

/// Qui il est, ce qu'il enseigne, et les séances qui lui manquent.
class TeacherLead extends StatelessWidget {
  final TeacherJournal teacher;

  const TeacherLead(this.teacher, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final missing = teacher.missing.length;
    final reminder = teacher.reminder;
    return SuiviLead(
      tile: TeacherAvatar(teacher),
      title: TeacherJournalLabels.name(l10n, teacher),
      subtitle: TeacherJournalLabels.subjects(l10n, teacher),
      pills: missing == 0
          ? null
          : Text(
              [
                l10n.tjnMissing(missing),
                if (reminder != null)
                  l10n.tjnReminded(
                    TeacherJournalLabels.moment(context, reminder.at),
                  ),
              ].join(', '),
              style: AppTypography.bodySmall.copyWith(
                color: reminder == null
                    ? AppColors.error
                    : AppColors.warningInk,
                fontWeight: FontWeight.w500,
              ),
            ),
    );
  }
}

/// « 2 sur 3 » et sa jauge ; rien à remplir encore : un tiret.
class TeacherFilled extends StatelessWidget {
  final TeacherJournal teacher;

  const TeacherFilled(this.teacher, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final TeacherJournal(:filled, :due) = teacher;
    if (due == 0) {
      return Text(
        l10n.tjnNothingDue,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      );
    }
    return Semantics(
      label: l10n.tjnFilled(filled, due),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tight,
        children: [
          ResultsGauge(
            percent: filled * 100 / due,
            color: filled >= due ? AppColors.vertSavane : AppColors.orDoux,
            height: AppDimensions.crsGauge,
            roundEnd: true,
          ),
          Text(
            l10n.tjnFilledOf(filled, due),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ses cours en retard sur le programme.
class TeacherProgramme extends StatelessWidget {
  final TeacherJournal teacher;

  const TeacherProgramme(this.teacher, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = teacher.lateCourses;
    return late > 0
        ? EteeloTonePill(
            icon: Icons.history_rounded,
            label: l10n.tjnLateCourses(late),
            ink: AppColors.error,
            soft: AppColors.crsLowSoft,
            maxLines: 2,
          )
        : Text(
            l10n.tjnNoLateCourse,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          );
  }
}

/// Les séances manquantes, une puce chacune.
class MissingSessions extends StatelessWidget {
  final List<MissingSession> sessions;
  final ValueChanged<MissingSession> onOpen;

  const MissingSessions(this.sessions, {super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final session in sessions)
        OutlinedButton(
          onPressed: () => onOpen(session),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            backgroundColor: AppColors.crsLowSoft,
            side: BorderSide(color: AppColors.error.withValues(alpha: 0.2)),
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
            textStyle: AppTypography.labelMedium,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
          ),
          child: Text(TeacherJournalLabels.session(context, session)),
        ),
    ],
  );
}
