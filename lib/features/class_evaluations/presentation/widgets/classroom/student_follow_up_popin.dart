import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un élève signalé : les cours à surveiller, et pourquoi. Les
/// flèches parcourent la liste affichée.
class StudentFollowUpPopin extends StatefulWidget {
  final ClassEvaluations data;
  final int index;
  final ValueChanged<String> onOpenCourse;

  const StudentFollowUpPopin({
    super.key,
    required this.data,
    required this.index,
    required this.onOpenCourse,
  });

  @override
  State<StudentFollowUpPopin> createState() => _StudentFollowUpPopinState();
}

class _StudentFollowUpPopinState extends State<StudentFollowUpPopin> {
  late int _index = widget.index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = widget.data.inDifficulty[_index];
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: NamedAvatar(
        id: student.id,
        name: student.name,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: widget.data.name,
      title: student.name,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.flag_outlined,
              l10n.oevCoursesToWatch(student.alerts.length),
            ),
            CoursHeroMeta(
              Icons.menu_book_outlined,
              l10n.oevGradedCourses(student.gradedCourses),
            ),
          ],
        ),
      ],
      body: KubaPopinCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, alert) in student.alerts.indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onOpenCourse(alert.courseId);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(alert.branch, style: AppTypography.titleSmall),
                            Text(
                              ClassEvaluationLabels.reasons(
                                l10n,
                                reasons: alert.reasons,
                                drop: alert.drop,
                                absences: alert.absences,
                              ),
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PercentPill(percent: alert.percent),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMutedAa,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      foot: PopinPager(
        index: _index,
        count: widget.data.inDifficulty.length,
        onIndex: (i) => setState(() => _index = i),
        label: l10n.oevClose,
        icon: Icons.check_rounded,
        onOpen: () => Navigator.of(context).pop(),
      ),
    );
  }
}
