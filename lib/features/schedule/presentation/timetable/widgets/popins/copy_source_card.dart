import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/room_label.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/timetable_mini_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe à copier : sa semaine en miniature, « 30 séances · Salle 14 » et
/// son état.
class CopySourceCard extends StatelessWidget {
  final CopySource source;
  final ClassTimetableView target;
  final bool selected;
  final VoidCallback onTap;

  const CopySourceCard({
    super.key,
    required this.source,
    required this.target,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // La teinte d'une séance est celle de sa branche dans la classe d'arrivée.
    final domainByBranch = {
      for (final c in target.programme) c.branchId: c.domainId,
    };
    final room = roomLabel(l10n, source.classroom.room);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      child: MergeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.brLg,
            child: EdgedPanel(
              tone: selected
                  ? AppColors.bleuArdoise
                  : source.isDraft
                  ? AppColors.vertSavane
                  : AppColors.terreCuite,
              radius: AppRadius.brLg,
              tinted: selected,
              strong: selected,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    TimetableMiniGrid(
                      slots: target.slots,
                      cells: source.cells,
                      toneOf: (cell) => CourseDomainTones.forDomain(
                        domainByBranch[source.branchByCours[cell.coursId]],
                        target.domainOrder,
                      ).ink,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            source.classroom.name,
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            [
                              l10n.agdTtSessionsCount(source.sessionCount),
                              if (room.isNotEmpty) room,
                            ].join(' · '),
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (source.isDraft)
                      TimetableBadge.pending(l10n.classTimetableDraft)
                    else
                      TimetableBadge.good(l10n.classTimetablePublished),
                    if (selected)
                      const Icon(
                        Icons.check_rounded,
                        size: AppDimensions.agdTtStepIcon,
                        color: AppColors.bleuArdoise,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
