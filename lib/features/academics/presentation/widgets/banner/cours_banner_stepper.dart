import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// ‹ « Cette semaine » › sur le bandeau sombre du module Cours, et le
/// raccourci « Aujourd'hui » dès qu'on s'en éloigne.
class CoursBannerStepper extends StatelessWidget {
  final String label;
  final String previousTooltip;
  final String nextTooltip;

  /// `null` : flèche éteinte.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Le retour à la période en cours ; `null` : on y est.
  final (String, VoidCallback)? home;

  /// Toute la largeur, au téléphone : les flèches aux deux bouts.
  final bool expand;

  const CoursBannerStepper({
    super.key,
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onPrevious,
    required this.onNext,
    this.home,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Semantics(
      liveRegion: true,
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.resultsBannerControl.copyWith(
          color: AppColors.kubaBannerOnMuted,
        ),
      ),
    );
    final middle = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        text,
        if (home case (final label, final onTap))
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.orDoux,
              textStyle: AppTypography.resultsBannerControl,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
            ),
            child: Text(label),
          ),
      ],
    );
    return Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        CoursBannerArrow(
          Icons.chevron_left_rounded,
          previousTooltip,
          onPrevious,
        ),
        Flexible(fit: expand ? FlexFit.tight : FlexFit.loose, child: middle),
        CoursBannerArrow(Icons.chevron_right_rounded, nextTooltip, onNext),
      ],
    );
  }
}

/// Une flèche du bandeau sombre ; éteinte sans geste.
class CoursBannerArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const CoursBannerArrow(this.icon, this.tooltip, this.onPressed, {super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.kubaBannerOn,
      disabledForegroundColor: AppColors.kubaBannerOnFaint,
      backgroundColor: AppColors.calendarBannerVeil,
      disabledBackgroundColor: AppColors.calendarBannerVeil,
      fixedSize: const Size.square(AppDimensions.minTouchTarget),
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: AppColors.calendarBannerVeilBorder),
      ),
    ),
  );
}
