import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les habits d'un bouton de la fiche et de l'aperçu du ticket.
enum ReceiptButtonTone {
  /// Contour gris, encre bleu nuit (« Reçu A4 », « Fermer »).
  outline(
    fill: AppColors.surfaceRaised,
    hover: AppColors.finReceiptHover,
    ink: AppColors.financeInk,
    border: AppColors.finReceiptButtonBorder,
  ),

  /// Le geste principal, terre cuite.
  primary(
    fill: AppColors.terreCuite,
    hover: AppColors.finReceiptTerreHover,
    ink: AppColors.blancCasse,
  ),

  /// « Annuler le versement », avant le choix du motif.
  dangerOutline(
    fill: AppColors.surfaceRaised,
    hover: AppColors.finReceiptCancelHover,
    ink: AppColors.finDashCancel,
    border: AppColors.finReceiptCancelBorder,
  ),

  /// « Corriger ».
  blueOutline(
    fill: AppColors.surfaceRaised,
    hover: AppColors.finReceiptHover,
    ink: AppColors.bleuArdoise,
    border: AppColors.finReceiptCorrectBorder,
  ),

  /// « Compte de l'élève ».
  blueSoft(
    fill: AppColors.finReceiptAccountWash,
    hover: AppColors.finReceiptChosen,
    ink: AppColors.bleuArdoise,
    border: AppColors.finReceiptCorrectBorder,
  ),

  /// La confirmation d'une annulation, d'une correction.
  danger(
    fill: AppColors.finDashCancel,
    hover: AppColors.finCollectLateInk,
    ink: AppColors.blancCasse,
  ),
  blue(
    fill: AppColors.bleuProfond,
    hover: AppColors.bleuArdoise,
    ink: AppColors.blancCasse,
  );

  final Color fill;
  final Color hover;
  final Color ink;
  final Color? border;

  const ReceiptButtonTone({
    required this.fill,
    required this.hover,
    required this.ink,
    this.border,
  });
}

/// Un bouton de la fiche : [height] dp à l'œil, 48 dp sous le doigt. Le fond
/// se teinte au survol ; [busy] remplace l'icône par un anneau qui tourne.
class ReceiptButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailing;
  final VoidCallback? onPressed;
  final ReceiptButtonTone tone;
  final double height;
  final bool busy;
  final bool square;

  const ReceiptButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.tone = ReceiptButtonTone.outline,
    this.height = AppDimensions.finReceiptButton,
    this.busy = false,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    final border = tone.border;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AppDimensions.finReceiptInset,
          vertical: AppSpacing.xs,
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      elevation: const WidgetStatePropertyAll(0),
      animationDuration: etDuration(context, AppMotion.medium),
      textStyle: WidgetStatePropertyAll(
        AppTypography.finance.copyWith(fontWeight: FontWeight.w600),
      ),
      shape: WidgetStatePropertyAll(
        square
            ? const RoundedRectangleBorder(borderRadius: AppRadius.brSm)
            : const StadiumBorder(),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) {
          return border == null
              ? tone.fill.withValues(alpha: 0.45)
              : AppColors.surfaceRaised;
        }
        return s.contains(WidgetState.hovered) ? tone.hover : tone.fill;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) && border != null
            ? AppColors.textMuted
            : tone.ink,
      ),
      side: border == null
          ? null
          : WidgetStateProperty.resolveWith(
              (s) => BorderSide(
                color:
                    s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.focused)
                    ? tone.ink.withValues(alpha: 0.55)
                    : border,
              ),
            ),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox.square(
            dimension: AppDimensions.finReceiptIcon,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: onPressed == null && border != null ? null : tone.ink,
            ),
          )
        else if (icon case final icon?)
          Icon(icon, size: AppDimensions.finReceiptButtonIcon),
        if (busy || icon != null) const SizedBox(width: AppSpacing.tight),
        Flexible(child: Text(label, maxLines: 2, textAlign: TextAlign.center)),
        if (trailing case final trailing?) ...[
          const SizedBox(width: AppSpacing.tight),
          Icon(trailing, size: AppDimensions.finReceiptButtonIcon),
        ],
      ],
    );
    return border == null
        ? FilledButton(onPressed: onPressed, style: style, child: child)
        : OutlinedButton(onPressed: onPressed, style: style, child: child);
  }
}
