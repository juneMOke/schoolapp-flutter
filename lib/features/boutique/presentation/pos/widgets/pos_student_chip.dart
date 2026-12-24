import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève d'un article : à désigner (contour), ou désigné et retirable.
class PosStudentChip extends StatelessWidget {
  final CartBeneficiary? student;
  final String label;

  /// Le prix l'attend : la puce passe à l'ocre.
  final bool needed;
  final VoidCallback onPick;
  final VoidCallback onClear;

  const PosStudentChip({
    super.key,
    required this.student,
    required this.label,
    this.needed = false,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final chosen = student;
    final tone = needed ? EtTone.warn : EtTone.info;
    final text = chosen == null
        ? label
        : [chosen.fullName, ?chosen.classroomLabel].join(' · ');
    return Material(
      color: chosen != null || needed ? tone.soft : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brPill,
        side: BorderSide(
          color: needed ? tone.strong : AppColors.finCollectFieldBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InkWell(
              onTap: onPick,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        chosen == null
                            ? Icons.person_add_alt
                            : Icons.person_outline,
                        size: AppDimensions.boutiquePosCardIcon,
                        color: tone.strong,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          text,
                          style: AppTypography.bodySmall.copyWith(
                            color: needed ? tone.strong : AppColors.bleuArdoise,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (chosen != null)
            IconButton(
              onPressed: onClear,
              tooltip: AppLocalizations.of(
                context,
              )!.boutiquePosStudentRemove(chosen.fullName),
              icon: const Icon(
                Icons.close,
                size: AppDimensions.boutiquePosCardIcon,
              ),
              color: AppColors.bleuArdoise,
            ),
        ],
      ),
    );
  }
}
