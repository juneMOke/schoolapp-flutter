import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_status_pill.dart';

/// Une ligne de « Voir sa classe » (capture R16) : initiales, « NOM
/// POST-NOM Prénom », matricule · sexe ; « Nouveau » ou « à compléter ».
class AssistantClassRow extends StatelessWidget {
  final String personId;
  final String family;
  final String first;
  final String subtitle;

  /// « Nouveau » : l'élève qui vient d'être inscrit.
  final String? newTag;

  /// « à compléter » : un dossier à qui il manque quelque chose.
  final String? note;

  /// 1 = or plein, 0 = vert posé (M12 : l'or s'estompe).
  final double glow;

  const AssistantClassRow({
    super.key,
    required this.personId,
    required this.family,
    required this.first,
    required this.subtitle,
    this.newTag,
    this.note,
    this.glow = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isNew = newTag != null;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: isNew
          ? BoxDecoration(
              color: Color.lerp(
                AppColors.gestureOkSoft,
                AppColors.orDoux.withValues(alpha: 0.35),
                glow,
              ),
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: AppColors.gestureOk.withValues(alpha: 0.25),
              ),
            )
          : null,
      child: Row(
        children: [
          PersonAvatar(firstName: first, lastName: family, personId: personId),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: family,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (first.isNotEmpty) TextSpan(text: ' $first'),
                    ],
                  ),
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (newTag case final tag?)
            AssistantDuplicateStatusPill(
              label: tag,
              ink: AppColors.textOnDark,
              background: AppColors.gestureOk,
              icon: Icons.auto_awesome_outlined,
            )
          else if (note case final n?)
            Text(
              n,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.warningInk,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// Un chiffre du bandeau sombre (« Élèves inscrits 7 »).
class AssistantClassStat extends StatelessWidget {
  final String label;
  final String value;

  const AssistantClassStat({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.textOnDark.withValues(alpha: 0.08),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.textOnDark.withValues(alpha: 0.18)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textOnDark.withValues(alpha: 0.78),
          ),
        ),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// L'icône de la fenêtre « Voir sa classe », sur le bandeau sombre.
class AssistantClassBadge extends StatelessWidget {
  const AssistantClassBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.minTouchTarget,
    height: AppDimensions.minTouchTarget,
    decoration: BoxDecoration(
      color: AppColors.textOnDark.withValues(alpha: 0.12),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.textOnDark.withValues(alpha: 0.25)),
    ),
    child: const Icon(
      Icons.people_outline_rounded,
      size: AppDimensions.asstStepGlyph,
      color: AppColors.textOnDark,
    ),
  );
}
