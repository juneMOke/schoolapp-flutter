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

  const ResultsDashboardErrorState({
    super.key,
    required this.failure,
    this.onRetry,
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
        l10n.rtbErrorForbiddenMessage,
      ),
      _ => (l10n.rtbErrorServerTitle, l10n.rtbErrorServerMessage),
    };
    final retry =
        type == EteeloErrorType.forbidden ||
            type == EteeloErrorType.unauthorized ||
            onRetry == null
        ? null
        : EteeloButton.primary(
            label: l10n.rtbRetry,
            icon: Icons.refresh,
            onPressed: onRetry,
            fullWidth: false,
          );
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: retry,
      autofocusPrimaryAction: retry != null,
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
