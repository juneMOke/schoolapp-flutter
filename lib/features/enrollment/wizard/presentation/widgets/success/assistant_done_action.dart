import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un geste de l'écran de fin ; [primary] = l'encaissement, en terre cuite.
class AssistantDoneAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool primary;

  /// R16 : s'ouvre en fenêtre (dossier, fiche, classe) — petit glyphe.
  final bool window;

  /// « Et après ? » : mène ailleurs — flèche terre cuite.
  final bool onward;
  final VoidCallback? onTap;

  const AssistantDoneAction({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    this.primary = false,
    this.window = false,
    this.onward = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = primary ? AppColors.textOnDark : AppColors.textPrimary;
    final sub = primary
        ? AppColors.textOnDark.withValues(alpha: 0.85)
        : AppColors.textSecondary;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: primary ? AppColors.terreCuite : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brCard,
          side: primary
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.asstDoneActionIcon,
                  height: AppDimensions.asstDoneActionIcon,
                  decoration: BoxDecoration(
                    color: primary
                        ? AppColors.textOnDark.withValues(alpha: 0.18)
                        : AppColors.surfaceAlt,
                    borderRadius: AppRadius.brMd,
                  ),
                  child: Icon(
                    icon,
                    size: AppDimensions.asstStepGlyph,
                    color: primary
                        ? AppColors.textOnDark
                        : AppColors.bleuProfond,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelLarge.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        hint,
                        style: AppTypography.bodySmall.copyWith(color: sub),
                      ),
                    ],
                  ),
                ),
                Icon(
                  window
                      ? Icons.grid_view_outlined
                      : onward
                      ? Icons.arrow_forward_rounded
                      : Icons.chevron_right_rounded,
                  size: AppDimensions.asstStepGlyph,
                  color: onward && !primary
                      ? AppColors.terreCuite
                      : window && !primary
                      ? AppColors.textSecondary
                      : fg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Et après ? » suivi d'un filet jusqu'au bord (R16, capture de fin).
class AssistantDoneAfterHeading extends StatelessWidget {
  final String label;

  const AssistantDoneAfterHeading({super.key, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        label,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.bleuProfond,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      const Expanded(child: Divider(color: AppColors.border, height: 1)),
    ],
  );
}
