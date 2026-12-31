import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';

/// Les rôles d'un bouton de popin. [gold] : passer à l'étape suivante.
enum KubaButtonTone { primary, secondary, danger, outline, caution, gold }

/// Le bouton pilule de la maquette : terre cuite, bleu, rouge, contour, ou
/// contour ocre pour un geste à peser. [busy] :
/// la roue remplace l'icône et le geste est retenu, la couleur reste.
class KubaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final KubaButtonTone tone;
  final bool busy;

  /// La hauteur de la maquette ; jamais sous 48 au doigt.
  final double height;

  /// Texte à 12, icône et marges serrées (gestes posés dans une carte) ;
  /// faux par défaut.
  final bool dense;

  /// Coins arrondis plutôt que pilule : les gestes d'une ligne de liste. Faux
  /// par défaut.
  final bool squared;

  /// Éteint, un contour garde son fond clair au lieu du gris plein. Faux par
  /// défaut.
  final bool quietWhenDisabled;

  /// Éteint, un bouton plein pâlit au lieu de virer au gris (le récapitulatif
  /// de l'encaissement). Faux par défaut.
  final bool fadedWhenDisabled;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;

  const KubaButton({
    super.key,
    required this.label,
    this.icon,
    this.tone = KubaButtonTone.primary,
    this.busy = false,
    this.height = AppDimensions.finCollectPopinButton,
    this.dense = false,
    this.squared = false,
    this.quietWhenDisabled = false,
    this.fadedWhenDisabled = false,
    required this.onPressed,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final outline =
        tone == KubaButtonTone.outline || tone == KubaButtonTone.caution;
    final fill = switch (tone) {
      KubaButtonTone.primary => AppColors.terreCuite,
      KubaButtonTone.secondary => AppColors.bleuArdoise,
      KubaButtonTone.danger => AppColors.finCollectLateInk,
      KubaButtonTone.gold => AppColors.orDoux,
      KubaButtonTone.outline ||
      KubaButtonTone.caution => AppColors.surfaceRaised,
    };
    final ink = switch (tone) {
      KubaButtonTone.outline ||
      KubaButtonTone.gold => AppColors.financeInk,
      KubaButtonTone.caution => AppColors.boutiqueActesOchre,
      _ => AppColors.textOnDark,
    };
    return FilledButton(
      onPressed: busy ? null : onPressed,
      focusNode: focusNode,
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: ink,
        disabledBackgroundColor: busy || (outline && quietWhenDisabled)
            ? fill
            : fadedWhenDisabled
            ? fill.withValues(alpha: AppDimensions.finBillFieldOff)
            : AppColors.stateDisabled,
        disabledForegroundColor: busy || fadedWhenDisabled
            ? ink
            : AppColors.textMuted,
        minimumSize: Size(
          0,
          height < AppDimensions.minTouchTarget
              ? pointerTarget(context, height)
              : height,
        ),
        visualDensity: VisualDensity.standard,
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.md : AppSpacing.lg,
        ),
        side: outline
            ? BorderSide(
                color: tone == KubaButtonTone.caution
                    ? AppColors.orDoux
                    : AppColors.finCollectFieldBorder,
              )
            : null,
        shape: squared
            ? const RoundedRectangleBorder(borderRadius: AppRadius.brMd)
            : const StadiumBorder(),
        textStyle:
            (dense ? AppTypography.labelMedium : AppTypography.labelLarge)
                .copyWith(fontWeight: FontWeight.w600),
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
            Icon(
              i,
              size: dense
                  ? AppDimensions.detailMiniIconSize
                  : AppDimensions.finCollectHeadPadding,
            ),
          if (busy || icon != null) const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
