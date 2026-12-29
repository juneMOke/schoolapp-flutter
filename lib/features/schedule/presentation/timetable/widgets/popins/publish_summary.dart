import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/publish_check.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/timetable_mini_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La semaine à publier en miniature, ses séances et ses enseignants.
class PublishSummary extends StatelessWidget {
  final ClassTimetableView view;
  final PublishCheck check;

  const PublishSummary({super.key, required this.view, required this.check});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final domains = {for (final c in view.programme) c.coursId: c.domainId};
    return KubaPopinCard(
      child: Row(
        spacing: AppSpacing.md,
        children: [
          TimetableMiniGrid(
            slots: view.slots,
            cells: view.draft,
            toneOf: (cell) => CourseDomainTones.forDomain(
              domains[cell.coursId],
              view.domainOrder,
            ).ink,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.classTimetablePublishSessions(check.sessions),
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
                if (check.teachers > 0)
                  Text(
                    l10n.classTimetablePublishTeachers(check.teachers),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Les cours dont les heures ne tombent pas juste : un avertissement, la
/// publication reste possible.
class PublishVolumes extends StatelessWidget {
  final List<VolumeLine> lines;

  const PublishVolumes({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TimetableFinding.caution(
          l10n.agdTtNonConform(lines.length),
          note: l10n.agdTtNonConformOk,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(
              '· ${l10n.agdTtNonConformLine(line.course, line.placed, line.planned)}',
              style: AppTypography.labelSmall,
            ),
          ),
      ],
    );
  }
}
