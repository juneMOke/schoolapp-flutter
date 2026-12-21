import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';

/// « Même classe que … » : la saisie neuve lancée depuis l'écran de fin.
class AssistantSameClassBanner extends StatelessWidget {
  final String text;

  const AssistantSameClassBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) => AssistantRise(
    child: Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.orDoux.withValues(alpha: 0.14),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.group_add_outlined,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
