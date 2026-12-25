import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_rate_gauge.dart';

/// L'avatar cerclé d'une médaille, avec son rang en pastille.
class ResultsMedalAvatar extends StatelessWidget {
  final ResultsStudent student;
  final int medal;
  final double size;

  const ResultsMedalAvatar({
    super.key,
    required this.student,
    required this.medal,
    required this.size,
  });

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: ResultsMedal.colorsOf(medal)!,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.rdPodiumRing),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.rdPodiumRing - 1),
              child: resultsStudentAvatar(student, size),
            ),
          ),
        ),
      ),
      Positioned(
        right: -AppSpacing.xs,
        bottom: -AppSpacing.xs / 2,
        child: ResultsMedal(
          place: student.place ?? medal,
          size: AppDimensions.rdPodiumBadge,
          ringed: true,
        ),
      ),
    ],
  );
}

Widget resultsStudentAvatar(ResultsStudent s, double size) => PersonAvatar(
  firstName: s.prenom ?? s.postnom ?? '',
  lastName: s.nom,
  personId: s.studentId,
  size: size,
);

class ResultsPodiumStep extends StatelessWidget {
  final ResultsStudent student;
  final int medal;
  final bool showClass;

  /// Au téléphone : trois marches étroites, sans l'écart.
  final bool compact;

  const ResultsPodiumStep({
    super.key,
    required this.student,
    required this.medal,
    required this.showClass,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final first = medal == 1;
    final delta = compact ? null : student.deltaPts;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.tight : AppSpacing.sm,
        vertical: compact ? AppSpacing.md : AppSpacing.lg + AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        gradient: first
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppColors.rdPodiumFirst,
              )
            : null,
        borderRadius: BorderRadius.circular(AppDimensions.rdCardRadius),
        border: Border.all(
          color: first ? AppColors.rdPodiumLine : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: first ? AppColors.rdPodiumGlow : AppColors.rtbPanelShadow,
            blurRadius: first ? AppSpacing.xl : AppSpacing.md,
            offset: const Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      child: Column(
        children: [
          ResultsMedalAvatar(
            student: student,
            medal: medal,
            size: switch ((first, compact)) {
              (true, false) => AppDimensions.rdPodiumAvatarFirst,
              (false, false) => AppDimensions.rdPodiumAvatar,
              (true, true) => AppDimensions.rdPodiumAvatarSmallFirst,
              (false, true) => AppDimensions.rdPodiumAvatarSmall,
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            student.fullName,
            textAlign: TextAlign.center,
            maxLines: compact ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style:
                (compact ? AppTypography.bodySmall : AppTypography.titleSmall)
                    .copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
          ),
          if (showClass && student.classe != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              student.classe!,
              style: AppTypography.rdMicro.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          const Spacer(),
          ResultsCount(
            value: student.pourcentage,
            format: (v) => '${v.round()}%',
            style: AppTypography.rdStatFigure.copyWith(
              fontSize: compact
                  ? (first
                            ? AppTypography.headlineMedium
                            : AppTypography.titleLarge)
                        .fontSize
                  : first
                  ? AppTypography.rdRingFigure.fontSize
                  : null,
              color: first ? AppColors.rdAlmostInk : AppColors.bleuProfond,
            ),
          ),
          if (delta != null) ...[
            const SizedBox(height: AppSpacing.xs),
            ResultsTrendPill(delta: delta),
          ],
        ],
      ),
    );
  }
}
