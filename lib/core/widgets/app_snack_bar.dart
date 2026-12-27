import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Helpers centralisés pour afficher des [SnackBar] cohérents dans l'application.
abstract final class AppSnackBar {
  /// Durée d'un accusé qui porte un « Annuler » : assez pour lire et se
  /// raviser, pas assez pour encombrer le geste suivant.
  static const Duration undoDuration = Duration(seconds: 6);

  /// Affiche un [SnackBar] de succès.
  /// [actionLabel] + [onAction] posent un geste sur l'accusé — le « Annuler »
  /// d'un retrait, par exemple, qui ne ralentit pas le cas nominal comme le
  /// ferait une confirmation.
  ///
  /// [title] : une première ligne en gras, le message dessous ; aucune par
  /// défaut.
  static void showSuccess(
    BuildContext context,
    String message, {
    String? title,
    VoidCallback? onAction,
    String? actionLabel,
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message: message,
      title: title,
      variant: _AppSnackBarVariant.success,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Affiche un [SnackBar] d'erreur.
  ///
  /// [onRetry] + [retryLabel] (les deux requis ensemble) ajoutent une action
  /// « Réessayer » au toast (PARCOURS 21).
  static void showError(
    BuildContext context,
    String message, {
    VoidCallback? onRetry,
    String? retryLabel,
  }) {
    _show(
      context,
      message: message,
      variant: _AppSnackBarVariant.error,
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

  static void _show(
    BuildContext context, {
    required String message,
    required _AppSnackBarVariant variant,
    String? title,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onAction,
    String? actionLabel,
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

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                              ),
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
