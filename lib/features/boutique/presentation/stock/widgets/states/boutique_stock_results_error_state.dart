import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une zone n'a pas pu se lire : l'anatomie partagée, quatre familles. Un 403
/// ne propose jamais « Réessayer ».
class BoutiqueStockResultsErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback? onReconnect;

  const BoutiqueStockResultsErrorState({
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
        l10n.boutiqueStockNetworkTitle,
        l10n.boutiqueStockNetworkMessage,
      ),
      EteeloErrorType.unauthorized => (
        l10n.boutiqueStockSessionTitle,
        l10n.boutiqueStockSessionMessage,
      ),
      EteeloErrorType.forbidden => (
        l10n.boutiqueStockForbiddenTitle,
        l10n.boutiqueStockForbiddenMessage,
      ),
      EteeloErrorType.server || EteeloErrorType.unknown => (
        l10n.boutiqueStockServerTitle,
        l10n.boutiqueStockServerMessage,
      ),
    };
    final onReconnect = this.onReconnect;
    final action = switch (type) {
      EteeloErrorType.forbidden => null,
      EteeloErrorType.unauthorized =>
        onReconnect == null
            ? null
            : EteeloButton.primary(
                label: l10n.boutiqueStockReconnect,
                icon: Icons.lock_open_rounded,
                fullWidth: false,
                onPressed: onReconnect,
              ),
      _ => EteeloButton.primary(
        label: l10n.boutiqueStockRetry,
        icon: Icons.refresh_rounded,
        fullWidth: false,
        onPressed: onRetry,
      ),
    };
    final cause = failure;
    final incident = cause is ApiServerFailure ? cause.incidentId : null;
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: action,
      autofocusPrimaryAction: false,
      incidentCodeLabel: incident == null || incident.isEmpty
          ? null
          : l10n.boutiqueStockErrIncident(incident),
    );
  }
}
