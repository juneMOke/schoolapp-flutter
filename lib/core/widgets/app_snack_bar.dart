import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Helpers centralisés pour afficher des [SnackBar] cohérents dans l'application.
abstract final class AppSnackBar {
  /// Durée d'un accusé qui porte un « Annuler » : assez pour lire et se
  /// raviser, pas assez pour encombrer le geste suivant.
  static const Duration undoDuration = Duration(seconds: 6);

  /// Durée d'un accusé qui propose une suite (« Prévenir les familles »,
  /// « Réessayer ») : le temps de lire et de décider.
  static const Duration offerDuration = Duration(seconds: 10);

  /// Ce qu'une proposition attend, au plus, de l'envoi qui la justifie.
  static const Duration sendingDuration = Duration(seconds: 5);

  /// Affiche un [SnackBar] de succès.
  /// [actionLabel] + [onAction] posent un geste sur l'accusé — le « Annuler »
  /// d'un retrait, par exemple, qui ne ralentit pas le cas nominal comme le
  /// ferait une confirmation.
  ///
  /// [title] : une première ligne en gras, le message dessous ; aucune par
  /// défaut. [persist] : avec un geste, l'accusé reste à l'écran jusqu'à ce
  /// qu'on le ferme (défaut de Flutter) ; `false` le retire après [duration].
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSuccess(
    BuildContext context,
    String message, {
    String? title,
    VoidCallback? onAction,
    String? actionLabel,
    Duration duration = const Duration(seconds: 4),
    bool? persist,
  }) {
    return _show(
      context,
      message: message,
      title: title,
      variant: _AppSnackBarVariant.success,
      duration: duration,
      persist: persist,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Affiche un [SnackBar] d'erreur.
  ///
  /// [onRetry] + [retryLabel] (les deux requis ensemble) ajoutent une action
  /// « Réessayer » au toast (PARCOURS 21). [persist] : voir [showSuccess].
  static void showError(
    BuildContext context,
    String message, {
    VoidCallback? onRetry,
    String? retryLabel,
    Duration duration = const Duration(seconds: 4),
    bool? persist,
  }) {
    _show(
      context,
      message: message,
      variant: _AppSnackBarVariant.error,
      duration: duration,
      persist: persist,
      onAction: onRetry,
      actionLabel: retryLabel,
    );
  }

  /// Affiche un [SnackBar] d'avertissement.
  static void showWarning(BuildContext context, String message) {
    _show(context, message: message, variant: _AppSnackBarVariant.warning);
  }

  /// Affiche un [SnackBar] d'information.
  static void showInfo(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message: message,
      title: title,
      variant: _AppSnackBarVariant.info,
      duration: duration,
    );
  }

  /// Affiche un [SnackBar] listant les erreurs de validation.
  ///
  /// [title] : libellé introductif (ex. « Veuillez corriger les champs suivants : »).
  /// [reasons] : liste des messages d'erreur individuels.
  static void showValidationErrors(
    BuildContext context, {
    required String title,
    required List<String> reasons,
  }) {
    final details = reasons
        .where((reason) => reason.trim().isNotEmpty)
        .map((reason) => '• ${reason.trim()}')
        .join('\n');
    final message = details.isEmpty ? title : '$title\n$details';

    _show(
      context,
      message: message,
      variant: _AppSnackBarVariant.warning,
      duration: const Duration(seconds: 6),
    );
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _show(
    BuildContext context, {
    required String message,
    required _AppSnackBarVariant variant,
    String? title,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onAction,
    String? actionLabel,
    bool? persist,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final style = switch (variant) {
      _AppSnackBarVariant.success => (
        icon: Icons.check_circle_rounded,
        background: AppColors.green,
        foreground: AppColors.surface,
      ),
      _AppSnackBarVariant.error => (
        icon: Icons.error_rounded,
        background: colors.errorContainer,
        foreground: colors.onErrorContainer,
      ),
      _AppSnackBarVariant.warning => (
        icon: Icons.warning_rounded,
        background: colors.tertiaryContainer,
        foreground: colors.onTertiaryContainer,
      ),
      _AppSnackBarVariant.info => (
        icon: Icons.info_rounded,
        background: colors.primaryContainer,
        foreground: colors.onPrimaryContainer,
      ),
    };

    final text = theme.textTheme.bodyMedium?.copyWith(
      color: style.foreground,
      fontWeight: FontWeight.w600,
    );

    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        duration: duration,
        persist: persist,
        behavior: SnackBarBehavior.floating,
        backgroundColor: style.background,
        margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingM,
          vertical: AppDimensions.spacingS,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.spacingM),
        ),
        action: (onAction != null && actionLabel != null)
            ? SnackBarAction(
                label: actionLabel,
                textColor: style.foreground,
                onPressed: onAction,
              )
            : null,
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(style.icon, size: 20, color: style.foreground),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: title == null
                  ? Text(message, style: text)
                  : Text.rich(
                      TextSpan(
                        text: '$title\n',
                        children: [
                          TextSpan(
                            text: message,
                            style: const TextStyle(fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      style: text,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AppSnackBarVariant { success, error, warning, info }
