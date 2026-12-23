import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';

/// Les trois rôles d'un bouton de l'encaissement.
enum CollectButtonTone { primary, danger, outline }

/// Le bouton pilule de la maquette : terre cuite, rouge ou contour. [busy] :
/// la roue remplace l'icône et le geste est retenu, la couleur reste.
class CollectButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final CollectButtonTone tone;
  final bool busy;

  /// La hauteur de la maquette ; jamais sous 48 au doigt.
  final double height;
  final VoidCallback? onPressed;

  const CollectButton({
    super.key,
    required this.label,
    this.icon,
    this.tone = CollectButtonTone.primary,
    this.busy = false,
    this.height = AppDimensions.finCollectPopinButton,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final outline = tone == CollectButtonTone.outline;
    final fill = switch (tone) {
      CollectButtonTone.primary => AppColors.terreCuite,
      CollectButtonTone.danger => AppColors.finCollectLateInk,
      CollectButtonTone.outline => AppColors.surfaceRaised,
    };
    final ink = outline ? AppColors.financeInk : AppColors.textOnDark;
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: ink,
        disabledBackgroundColor: busy ? fill : AppColors.stateDisabled,
        disabledForegroundColor: busy ? ink : AppColors.textMuted,
        minimumSize: Size(
          0,
          height < AppDimensions.minTouchTarget
              ? CollectLook.target(context, height)
              : height,
        ),
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        side: outline
            ? const BorderSide(color: AppColors.finCollectFieldBorder)
            : null,
        shape: const StadiumBorder(),
        textStyle: AppTypography.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            SizedBox.square(
              dimension: AppSpacing.lg,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.finCollectCheckBorder,
                color: ink,
              ),
            )
          else if (icon case final i?)
            Icon(i, size: AppDimensions.finCollectHeadPadding),
          if (busy || icon != null) const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
