import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte à choisir : le circuit, la nature d'un arriéré, « déjà payés ».
class WizardChoice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  final bool selected;
  final Color tone;

  /// `null` : ce choix n'est pas ouvert ; [hint] dit pourquoi.
  final VoidCallback? onTap;
  final Widget? child;

  const WizardChoice({
    super.key,
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.hint,
    this.tone = AppColors.bleuArdoise,
    this.child,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    enabled: onTap != null,
    button: true,
    child: Opacity(
      opacity: onTap == null ? AppDimensions.kubaBannerActionDisabled : 1,
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.standard),
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(
                  tone.withValues(alpha: 0.08),
                  AppColors.surfaceRaised,
                )
              : AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: selected ? tone : AppColors.border),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.brLg,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Icon(icon, color: selected ? tone : AppColors.textSecondary),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.labelLarge.copyWith(
                            color: selected ? tone : AppColors.financeInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (hint case final hint?)
                          Text(
                            hint,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ?child,
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? tone : AppColors.textMutedAa,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Des cartes de front, l'une sous l'autre à l'étroit.
class WizardChoices extends StatelessWidget {
  final List<Widget> children;

  const WizardChoices({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: children,
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [for (final child in children) Expanded(child: child)],
            ),
          ),
  );
}
