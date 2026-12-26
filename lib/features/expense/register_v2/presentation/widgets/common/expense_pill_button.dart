import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un geste posé dans une carte ou une ligne : 34 dessinés, 48 à toucher.
/// [ExpensePillButton.dialog] est celui des popins : 40 dessinés.
class ExpensePillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  final double height;

  /// Coins arrondis de 12 au lieu d'une pilule.
  final bool squared;

  /// Le geste attend une réponse : une roue à la place de l'icône.
  final bool loading;

  /// Plein terre cuite ; faux : contour clair.
  final bool primary;

  /// L'encre du contour ; `null` : le bleu profond.
  final Color? ink;

  /// Ce qu'un bouton grisé explique.
  final String? tooltip;

  const ExpensePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.ink,
    this.tooltip,
    this.loading = false,
    this.squared = false,
  }) : height = AppDimensions.depPillButton;

  /// Dans une ligne ou une carte de la file : 36 dessinés.
  const ExpensePillButton.row({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.ink,
    this.tooltip,
    this.squared = false,
  }) : height = AppDimensions.depRowButton,
       loading = false;

  const ExpensePillButton.dialog({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.ink,
    this.tooltip,
    this.loading = false,
    this.height = AppDimensions.depDialogButton,
  }) : squared = false;

  @override
  Widget build(BuildContext context) {
    final dialog = height > AppDimensions.depRowButton;
    final inRow = height == AppDimensions.depRowButton;
    final ink =
        this.ink ?? (dialog ? AppColors.bleuArdoise : AppColors.bleuProfond);
    final off = onPressed == null;
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(0, height),
      padding: EdgeInsets.symmetric(
        horizontal: squared
            ? AppSpacing.gridGap
            : inRow || dialog && !primary
            ? AppSpacing.lg
            : AppDimensions.depTilePadH,
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      shape: squared
          ? const RoundedRectangleBorder(borderRadius: AppRadius.brMd)
          : const StadiumBorder(),
      backgroundColor: primary
          ? off
                ? AppColors.depDayTrack
                : AppColors.terreCuite
          : AppColors.surfaceRaised,
      foregroundColor: primary ? AppColors.kubaBannerOn : ink,
      side: primary
          ? BorderSide.none
          : BorderSide(
              color: dialog
                  ? ink
                  : inRow
                  ? AppColors.depPillBorder
                  : this.ink?.withValues(alpha: 0.45) ??
                        AppColors.depPillBorder,
            ),
      textStyle: squared
          ? AppTypography.depControl.copyWith(fontWeight: FontWeight.w600)
          : primary || dialog || inRow
          ? AppTypography.depAction
          : AppTypography.depAction.copyWith(fontSize: 13.5),
    );
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final button = icon == null && !loading
        ? OutlinedButton(onPressed: onPressed, style: style, child: text)
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: loading
                ? const SizedBox.square(
                    dimension: AppDimensions.depDialogButtonIcon,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, size: AppDimensions.depDialogButtonIcon),
            label: text,
          );
    final tip = tooltip;
    return tip == null ? button : Tooltip(message: tip, child: button);
  }
}

/// « Annuler » d'une popin : un mot, sans cadre.
class ExpenseDialogCancel extends StatelessWidget {
  final VoidCallback? onPressed;

  /// `null` : « Annuler ».
  final String? label;

  const ExpenseDialogCancel({super.key, required this.onPressed, this.label});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      foregroundColor: AppColors.bleuArdoise,
      textStyle: AppTypography.depAction,
    ),
    child: Text(label ?? AppLocalizations.of(context)!.expenseFormCancel),
  );
}
