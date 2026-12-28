import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le pavé d'icône d'un cours, à la teinte de son domaine ; [blocked] :
/// interdit, sur rouge pâle.
class CourseIconTile extends StatelessWidget {
  final Color tone;
  final bool blocked;

  const CourseIconTile({super.key, required this.tone, this.blocked = false});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.agdTtTile,
    height: AppDimensions.agdTtTile,
    decoration: BoxDecoration(
      color: blocked ? AppColors.agdTtConflictSurface : tone,
      borderRadius: AppRadius.brMd,
    ),
    child: Icon(
      blocked ? Icons.block_rounded : Icons.import_contacts_rounded,
      size: AppDimensions.agdTtStepIcon,
      color: blocked ? AppColors.error : AppColors.textOnDark,
    ),
  );
}

/// Un état en pilule : « reste 2 h », « Publié », « Conflit ».
class TimetableBadge extends StatelessWidget {
  final String label;
  final Color ink;
  final Color background;
  final IconData? icon;

  const TimetableBadge({
    super.key,
    required this.label,
    required this.ink,
    required this.background,
    this.icon,
  });

  const TimetableBadge.good(this.label, {super.key})
    : ink = AppColors.vertSavane,
      background = AppColors.feeStatusPaidSoft,
      icon = null;

  const TimetableBadge.pending(this.label, {super.key})
    : ink = AppColors.ambreInk,
      background = AppColors.feeStatusPartialSoft,
      icon = null;

  const TimetableBadge.blocked(this.label, {super.key})
    : ink = AppColors.error,
      background = AppColors.agdTtConflictSurface,
      icon = Icons.block_rounded;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        if (icon case final icon?) Icon(icon, size: AppSpacing.md, color: ink),
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: AppTypography.labelSmall.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Un constat sur toute la largeur, pastille pleine devant : vert (rien à
/// signaler), ambre (à savoir) ou rouge (retient la publication).
class TimetableFinding extends StatelessWidget {
  final String label;
  final String? note;
  final IconData icon;
  final Color tone;
  final Color ink;
  final Color background;

  const TimetableFinding.good(this.label, {super.key, this.note})
    : icon = Icons.check_rounded,
      tone = AppColors.vertSavane,
      ink = AppColors.vertSavane,
      background = AppColors.feeStatusPaidSoft;

  const TimetableFinding.caution(this.label, {super.key, this.note})
    : icon = Icons.warning_amber_rounded,
      tone = AppColors.ambreInk,
      ink = AppColors.ambreInk,
      background = AppColors.feeStatusPartialSoft;

  const TimetableFinding.blocking(this.label, {super.key, this.note})
    : icon = Icons.block_rounded,
      tone = AppColors.error,
      ink = AppColors.error,
      background = AppColors.agdTtConflictSurface;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: background, borderRadius: AppRadius.brMd),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Container(
          width: AppSpacing.xl,
          height: AppSpacing.xl,
          decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          child: Icon(
            icon,
            size: AppDimensions.agendaTileIcon,
            color: AppColors.textOnDark,
          ),
        ),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (note case final note?)
                Text(note, style: AppTypography.labelSmall),
            ],
          ),
        ),
      ],
    ),
  );
}
