import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le bandeau des popins Dépenses : filet or, sur-titre, titre Lora, une
/// phrase, et ce que la popin ajoute dessous.
class ExpenseDialogHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? hint;
  final Widget? bottom;

  /// La lueur du coin droit, qui dit la nature de la fenêtre ; `null` : bleue.
  final Color? glow;
  final VoidCallback onClose;

  const ExpenseDialogHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.onClose,
    this.hint,
    this.bottom,
    this.glow,
  });

  /// Les phrases posées sur le bandeau.
  static final TextStyle soft = AppTypography.bodySmall.copyWith(
    fontSize: 12.5,
    height: 1.45,
    color: AppColors.kubaBannerOnMuted,
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
      ),
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.modeSwitch,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.6,
                colors: [
                  (glow ?? AppColors.bleuArdoise).withValues(alpha: 0.35),
                  (glow ?? AppColors.bleuArdoise).withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        const KubaPatternLayer(),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: AppDimensions.depSheetEdge,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.orDoux,
                  AppColors.orDoux.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.depDialogPad,
            AppSpacing.lg + 1,
            AppDimensions.depDialogPad,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  Expanded(child: _words()),
                  _close(context),
                ],
              ),
              if (bottom case final bottom?) ...[
                const SizedBox(height: AppSpacing.sm + 2),
                bottom,
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _words() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        eyebrow,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.orDoux,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.xs - 1),
      Semantics(
        header: true,
        child: Text(
          title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.depDialogTitle,
        ),
      ),
      if (hint case final hint?) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(hint, style: soft),
      ],
    ],
  );

  /// Un carré de 38, 48 à toucher.
  Widget _close(BuildContext context) => SizedBox.square(
    dimension: AppDimensions.depDialogClose,
    child: OverflowBox(
      maxWidth: AppDimensions.minTouchTarget,
      maxHeight: AppDimensions.minTouchTarget,
      child: IconButton(
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: onClose,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: AppDimensions.minTouchTarget,
          height: AppDimensions.minTouchTarget,
        ),
        icon: Container(
          width: AppDimensions.depDialogClose,
          height: AppDimensions.depDialogClose,
          decoration: BoxDecoration(
            color: AppColors.kubaBannerOn.withValues(alpha: 0.12),
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.close_rounded,
            size: AppDimensions.depDialogCloseIcon,
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
    ),
  );
}
