import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/keyboard/activate_shortcuts.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

class AppConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final IconData? headerIcon;
  final Color? headerIconColor;
  final Color? headerIconBackgroundColor;
  final IconData? confirmIcon;
  final Color? confirmButtonColor;
  final Color? confirmForegroundColor;

  /// Ce qui suit le message (décompte, blocages, avertissements), posé sous
  /// lui dans la même zone défilante. `null` : le message seul.
  final Widget? details;

  /// Faux : « Confirmer » est inactif (un blocage est montré dans [details]).
  final bool confirmEnabled;

  const AppConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.isDestructive = false,
    this.headerIcon,
    this.headerIconColor,
    this.headerIconBackgroundColor,
    this.confirmIcon,
    this.confirmButtonColor,
    this.confirmForegroundColor,
    this.details,
    this.confirmEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final resolvedHeaderIconColor =
        headerIconColor ??
        (isDestructive ? AppColors.danger : AppColors.bleuArdoise);
    final resolvedHeaderIconBackgroundColor =
        headerIconBackgroundColor ??
        (isDestructive
            ? AppColors.financeDetailDangerSoft
            : AppColors.bleuArdoise.withValues(alpha: 0.12));
    final resolvedConfirmButtonColor =
        confirmButtonColor ??
        (isDestructive ? colorScheme.error : AppColors.bleuArdoise);
    final resolvedConfirmForegroundColor =
        confirmForegroundColor ??
        (isDestructive ? colorScheme.onError : AppColors.blancCasse);
    final resolvedHeaderIcon =
        headerIcon ??
        (isDestructive
            ? Icons.warning_amber_rounded
            : Icons.help_outline_rounded);
    final resolvedConfirmIcon =
        confirmIcon ??
        (isDestructive ? Icons.delete_outline_rounded : Icons.check_rounded);
    final borderColor = isDestructive
        ? AppColors.danger.withValues(alpha: 0.24)
        : AppColors.borderStrong.withValues(alpha: 0.22);

    return Shortcuts(
      shortcuts: kActivateOncePerPress,
      child: AlertDialog(
        backgroundColor: AppColors.financeDetailCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        constraints: const BoxConstraints(
          minWidth: AppDimensions.dialogMinWidth,
          maxWidth: AppDimensions.confirmationDialogMaxWidth,
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingL,
          vertical: AppDimensions.spacingL,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.sectionCardRadius),
          side: BorderSide(color: borderColor),
        ),
        titlePadding: const EdgeInsets.fromLTRB(
          AppDimensions.detailCardPadding,
          AppDimensions.detailCardPadding,
          AppDimensions.detailCardPadding,
          AppDimensions.spacingS,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          AppDimensions.detailCardPadding,
          0,
          AppDimensions.detailCardPadding,
          AppDimensions.spacingM,
        ),
        title: Row(
          children: [
            Container(
              width: AppDimensions.spacingXL + AppDimensions.spacingXS,
              height: AppDimensions.spacingXL + AppDimensions.spacingXS,
              decoration: BoxDecoration(
                color: resolvedHeaderIconBackgroundColor,
                borderRadius: BorderRadius.circular(AppDimensions.spacingM),
              ),
              child: Icon(
                resolvedHeaderIcon,
                size: AppDimensions.spacingL,
                color: resolvedHeaderIconColor,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: _content(),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(
          AppDimensions.detailCardPadding,
          0,
          AppDimensions.detailCardPadding,
          AppDimensions.detailCardPadding,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  // Entrée confirme une action ordinaire ; une action
                  // destructrice garde le focus sur « Annuler » : une touche
                  // pressée par réflexe ne détruit rien.
                  child: OutlinedButton.icon(
                    autofocus: isDestructive,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                      // Le bouton remplit sa moitié, contenu centré : au
                      // téléphone, « Supprimer » s'y coupait en deux.
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingS,
                      ),
                      side: const BorderSide(color: AppColors.borderStrong),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: AppDimensions.spacingM,
                    ),
                    label: Text(
                      cancelLabel,
                      style: AppTextStyles.action.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: FilledButton.icon(
                    autofocus: !isDestructive && confirmEnabled,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingS,
                      ),
                      backgroundColor: resolvedConfirmButtonColor,
                      foregroundColor: resolvedConfirmForegroundColor,
                    ),
                    onPressed: confirmEnabled
                        ? () => Navigator.of(context).pop(true)
                        : null,
                    icon: Icon(
                      resolvedConfirmIcon,
                      size: AppDimensions.spacingM,
                    ),
                    label: Text(
                      confirmLabel,
                      style: AppTextStyles.action.copyWith(
                        color: confirmEnabled
                            ? resolvedConfirmForegroundColor
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    final text = Text(
      message,
      style: AppTextStyles.body.copyWith(
        color: AppColors.textSecondary,
        height: 1.45,
      ),
    );
    final more = details;
    if (more == null) return text;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          text,
          const SizedBox(height: AppDimensions.spacingS),
          more,
        ],
      ),
    );
  }
}

Future<bool> showAppConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = false,
  bool barrierDismissible = true,
  IconData? headerIcon,
  Color? headerIconColor,
  Color? headerIconBackgroundColor,
  IconData? confirmIcon,
  Color? confirmButtonColor,
  Color? confirmForegroundColor,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => AppConfirmationDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      isDestructive: isDestructive,
      headerIcon: headerIcon,
      headerIconColor: headerIconColor,
      headerIconBackgroundColor: headerIconBackgroundColor,
      confirmIcon: confirmIcon,
      confirmButtonColor: confirmButtonColor,
      confirmForegroundColor: confirmForegroundColor,
    ),
  );

  return result ?? false;
}
