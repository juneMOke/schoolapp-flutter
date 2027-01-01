import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le message d'erreur d'étape (D5) : bandeau rouge sous la carte, qui
/// tremble à chaque nouvel essai ([attempt]).
class AssistantIssueBanner extends StatelessWidget {
  final String message;
  final int attempt;

  const AssistantIssueBanner({
    super.key,
    required this.message,
    required this.attempt,
  });

  @override
  Widget build(BuildContext context) {
    // M6 : le bandeau monte, puis tremble ; rejoué à chaque essai.
    return AssistantRise(
      child: AssistantShake(
        trigger: attempt,
        child: Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline_rounded, color: AppColors.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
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
