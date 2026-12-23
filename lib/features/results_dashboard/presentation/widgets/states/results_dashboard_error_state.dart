import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'erreur du tableau de bord Résultats, sur l'anatomie partagée : réseau
/// (Réessayer), 401 (se reconnecter : repris globalement), 403 (jamais
/// « Réessayer » : réessayer un droit qu'on n'a pas ne le donne pas),
/// 500 (Réessayer, avec le code d'incident à citer).
class ResultsDashboardErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback? onRetry;

  /// Sans eux, l'erreur reste sans bouton (petites zones).
  final VoidCallback? onReconnect;
  final VoidCallback? onContactAdmin;

  /// Le refus d'accès d'une autre page ; celui du tableau de bord sans lui.
  final String? forbiddenMessage;

  const ResultsDashboardErrorState({
    super.key,
    required this.failure,
    this.onRetry,
    this.onReconnect,
    this.onContactAdmin,
    this.forbiddenMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    final incident = failure is ApiErrorDetails
        ? (failure as ApiErrorDetails).incidentId
        : null;
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.rtbErrorNetworkTitle,
        l10n.rtbErrorNetworkMessage,
      ),
      EteeloErrorType.unauthorized => (
        l10n.rtbErrorUnauthorizedTitle,
        l10n.rtbErrorUnauthorizedMessage,
      ),
      EteeloErrorType.forbidden => (
        l10n.rtbErrorForbiddenTitle,
        forbiddenMessage ?? l10n.rtbErrorForbiddenMessage,
      ),
      _ => (l10n.rtbErrorServerTitle, l10n.rtbErrorServerMessage),
    };
    final (label, icon, onPressed) = switch (type) {
      EteeloErrorType.unauthorized => (
        l10n.myCoursesErrorReconnect,
        Icons.login_rounded,
        onReconnect,
      ),
      EteeloErrorType.forbidden => (
        l10n.myCoursesErrorContactAdmin,
        Icons.support_agent_rounded,
        onContactAdmin,
      ),
      _ => (l10n.rtbRetry, Icons.refresh_rounded, onRetry),
    };
    final action = onPressed == null
        ? null
        : EteeloButton.primary(
            label: label,
            icon: icon,
            onPressed: onPressed,
            fullWidth: false,
          );
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: action,
      autofocusPrimaryAction: action != null,
      incidentCodeLabel:
          type == EteeloErrorType.server &&
              incident != null &&
              incident.trim().isNotEmpty
          ? l10n.rtbErrorIncident(incident)
          : null,
      fullWidthCard: true,
    );
  }
}
