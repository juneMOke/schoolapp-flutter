import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'écran n'a pas pu lire le barème : l'anatomie partagée, quatre familles
/// (réseau, 401, 403, serveur / stockage). Un 403 ne propose jamais
/// « Réessayer ».
class FinFeesResultsErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback? onReconnect;

  const FinFeesResultsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
    this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.finFeesNetworkTitle,
        l10n.finFeesNetworkMessage,
      ),
      EteeloErrorType.unauthorized => (
        l10n.finFeesSessionTitle,
        l10n.finFeesSessionMessage,
      ),
      EteeloErrorType.forbidden => (
        l10n.finFeesForbiddenTitle,
        l10n.finFeesForbiddenMessage,
      ),
      EteeloErrorType.server || EteeloErrorType.unknown => (
        l10n.finFeesLoadErrorTitle,
        l10n.finFeesLoadErrorMessage,
      ),
    };
    final onReconnect = this.onReconnect;
    final Widget? action = switch (type) {
      EteeloErrorType.forbidden => null,
      EteeloErrorType.unauthorized =>
        onReconnect == null
            ? null
            : EteeloButton.primary(
                label: l10n.finFeesReconnect,
                icon: Icons.lock_open_rounded,
                fullWidth: false,
                onPressed: onReconnect,
              ),
      _ => EteeloButton.primary(
        label: l10n.finFeesRetry,
        icon: Icons.refresh_rounded,
        fullWidth: false,
        onPressed: onRetry,
      ),
    };
    final incident = failure is ApiServerFailure
        ? (failure as ApiServerFailure).incidentId
        : null;
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: action,
      autofocusPrimaryAction: action != null,
      incidentCodeLabel: incident == null || incident.isEmpty
          ? null
          : l10n.finFeesErrIncident(incident),
    );
  }
}
