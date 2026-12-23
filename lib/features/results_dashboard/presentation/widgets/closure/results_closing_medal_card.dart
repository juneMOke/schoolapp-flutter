import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class ResultsClosingMedalCard extends StatelessWidget {
  final ResultsStudent student;

  /// 0 : or, 1 : argent, 2 : bronze.
  final int medal;
  final bool compact;

  const ResultsClosingMedalCard({
    super.key,
    required this.student,
    required this.medal,
    this.compact = false,
  });

  static const _medals = [
    (AppColors.rtbGold, AppColors.rtbGoldFrom, AppColors.rtbGoldTo),
    (AppColors.rtbSilver, AppColors.rtbSilverFrom, AppColors.rtbSilverTo),
    (AppColors.rtbBronze, AppColors.rtbBronzeFrom, AppColors.rtbBronzeTo),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, from, to) = _medals[medal];
    final align = compact ? TextAlign.start : TextAlign.center;
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        PersonAvatar(
          firstName: student.prenom ?? student.postnom ?? '',
          lastName: student.nom,
          personId: student.studentId,
          size: compact
              ? AppDimensions.rdStepAvatarCompact
              : AppDimensions.rdStepAvatar,
        ),
        Positioned(
          right: -AppSpacing.lg,
          bottom: -AppSpacing.sm,
          child: Container(
            height: AppDimensions.rdStepBadge,
            constraints: const BoxConstraints(
              minWidth: AppDimensions.rdStepBadge,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ink,
              borderRadius: AppRadius.brPill,
              border: Border.all(color: AppColors.surfaceRaised, width: 2),
            ),
            child: Text(
              l10n.rtbPodiumPlace('${student.place ?? medal + 1}'),
              textScaler: TextScaler.noScaling,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.surfaceRaised,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          student.fullName,
          textAlign: align,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          [student.classe, student.niveau].whereType<String>().join(' · '),
          textAlign: align,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
    final score = ResultsCount(
      value: student.pourcentage,
      format: (v) => '${v.round()}%',
      style: AppTypography.rdStatFigure.copyWith(color: AppColors.bleuProfond),
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.rdTilePad,
        vertical: compact ? AppDimensions.rdTilePad : AppDimensions.rdTabPad,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [from, to],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.rdTileRadius),
        border: Border.all(color: ink.withValues(alpha: 0.3)),
      ),
      child: compact
          ? Row(
              children: [
                avatar,
                const SizedBox(width: AppDimensions.rdStatColumnGap),
                Expanded(child: texts),
                const SizedBox(width: AppSpacing.sm),
                score,
              ],
            )
          : Column(
              children: [
                avatar,
                const SizedBox(height: AppSpacing.sm),
                texts,
                const SizedBox(height: AppSpacing.xs),
                score,
              ],
            ),
    );
  }
}
