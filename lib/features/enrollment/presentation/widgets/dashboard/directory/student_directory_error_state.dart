import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Erreur de la liste nominative (règle 10) : réseau, 401, 403, 500 ; un
/// 403 ne propose jamais « Réessayer ».
class StudentDirectoryErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;

  const StudentDirectoryErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 429 « un rendu PDF à la fois » (verrou du serveur) : rien de cassé,
    // l'agent réessaie dans un instant.
    if (failure is TooManyRequestsFailure) {
      return EteeloErrorResult(
        type: EteeloErrorType.server,
        title: l10n.dirErrorBusyTitle,
        message: l10n.dirErrorBusyMessage,
        primaryAction: EteeloButton.secondary(
          label: l10n.dirRetry,
          icon: Icons.refresh_rounded,
          fullWidth: false,
          onPressed: onRetry,
        ),
      );
    }
    final type = EteeloErrorType.fromFailure(failure);
    final forbidden = type == EteeloErrorType.forbidden;
    return EteeloErrorResult(
      type: type,
      title: switch (type) {
        EteeloErrorType.network => l10n.dirErrorNetworkTitle,
        EteeloErrorType.forbidden => l10n.dirErrorForbiddenTitle,
        _ => l10n.dirErrorServerTitle,
      },
      message: switch (type) {
        EteeloErrorType.network => l10n.dirErrorNetworkMessage,
        EteeloErrorType.forbidden => l10n.dirErrorForbiddenMessage,
        _ => l10n.dirErrorServerMessage,
      },
      primaryAction: forbidden
          ? null
          : EteeloButton.secondary(
              label: l10n.dirRetry,
              icon: Icons.refresh_rounded,
              fullWidth: false,
              onPressed: onRetry,
            ),
    );
  }
}
