import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les élèves signalés : d'abord ceux de trois cours ou plus.
class StudentsInDifficulty extends StatelessWidget {
  final List<StudentInDifficulty> students;
  final ValueChanged<int> onPreview;

  const StudentsInDifficulty({
    super.key,
    required this.students,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final many = students.where((s) => s.inManyCourses).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final (i, student) in students.indexed) ...[
          if (i == 0 && many > 0) _Heading(l10n.oevManyCourses(many)),
          if (i == many && many > 0)
            _Heading(l10n.oevFewCourses(students.length - many)),
          _StudentRow(student: student, onOpen: () => onPreview(i)),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(text, style: AppTypography.titleSmall),
    ),
  );
}

class _StudentRow extends StatelessWidget {
  /// Au-delà, « et 2 autres ».
  static const _shownCourses = 3;

  final StudentInDifficulty student;
  final VoidCallback onOpen;

  const _StudentRow({required this.student, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final more = student.alerts.length - _shownCourses;
    return Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              NamedAvatar(
                id: student.id,
                name: student.name,
                size: AppDimensions.crsTile,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(student.name, style: AppTypography.titleSmall),
                    Text(
                      l10n.oevCoursesToWatch(student.alerts.length),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                    Wrap(
                      spacing: AppSpacing.tight,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final a in student.alerts.take(_shownCourses))
                          _CourseChip(a),
                        if (more > 0) MutedLine(l10n.oevMore(more)),
                      ],
                    ),
                  ],
                ),
              ),
              EteeloRowEyeButton(
                tooltip: l10n.crsEvSee(student.name),
                onPressed: onOpen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseChip extends StatelessWidget {
  final StudentAlert alert;

  const _CourseChip(this.alert);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.chipPaddingH,
      vertical: AppDimensions.chipPaddingV,
    ),
    decoration: const BoxDecoration(
      color: AppColors.crsTodoSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      '${alert.branch} ${ClassEvaluationLabels.percent(alert.percent)}',
      style: AppTypography.labelMedium.copyWith(color: AppColors.warningInk),
    ),
  );
}
