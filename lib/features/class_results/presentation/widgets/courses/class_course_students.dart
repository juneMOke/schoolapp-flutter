import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les élèves d'un cours, du plus faible au plus fort : une pastille chacun,
/// qui ouvre sa fiche.
class ClassCourseStudents extends StatelessWidget {
  final ClassResultsCourse course;
  final ClassResults results;
  final ValueChanged<String> onStudent;

  const ClassCourseStudents({
    super.key,
    required this.course,
    required this.results,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marks =
        [
          for (final s in results.classes)
            if (s.parCours[course.ligneBaremeId] case final value?) (s, value),
        ]..sort((a, b) {
          final byValue = a.$2.compareTo(b.$2);
          return byValue != 0
              ? byValue
              : a.$1.identite.fullName.compareTo(b.$1.identite.fullName);
        });
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppDimensions.rdTilePad,
      ),
      child: marks.isEmpty
          ? Text(
              l10n.rcvCourseEmpty,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Wrap(
              spacing: AppDimensions.rdFriseCellGap,
              runSpacing: AppDimensions.rdFriseCellGap,
              children: [
                for (final (s, value) in marks)
                  _Chip(
                    student: s,
                    value: value,
                    seuil: results.entete.seuil,
                    onTap: () => onStudent(s.studentId),
                  ),
              ],
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  final ClassResultsStudent student;
  final double value;
  final int seuil;
  final VoidCallback onTap;

  const _Chip({
    required this.student,
    required this.value,
    required this.seuil,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final under = value < seuil;
    return Material(
      color: under ? AppColors.rdAlertRed : AppColors.surfaceRaised,
      shape: StadiumBorder(
        side: BorderSide(
          color: under ? AppColors.rdAlertRedLine : AppColors.rdNeutralCell,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.rdNextAvatar),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              end: AppDimensions.rdFriseGap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClassStudentAvatar(
                  identity: student.identite,
                  size: AppDimensions.rdChipAvatar,
                ),
                const SizedBox(width: AppDimensions.rdFriseCellGap),
                Flexible(
                  child: Text(
                    student.identite.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.bleuProfond,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs + 1),
                Text(
                  '${ClassRankingCells.whole(value, seuil)}%',
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    color: under
                        ? AppColors.rdLateInk
                        : value >= seuil + 20
                        ? AppColors.rdReadyInk
                        : AppColors.rdAlmostInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
