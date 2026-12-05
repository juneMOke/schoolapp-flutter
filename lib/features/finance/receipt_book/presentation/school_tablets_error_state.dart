import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_failure_text.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_error_action.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Erreur du registre des tablettes (règle n° 10) : réseau, 401, 403
/// (jamais « Réessayer »), 500 avec son code d'incident.
class SchoolTabletsErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const SchoolTabletsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    final incident = treasuryIncidentOf(failure);
    return EteeloErrorResult(
      type: type,
      minHeight: 0,
      title: switch (type) {
        EteeloErrorType.network => l10n.treasuryErrorNetworkTitle,
        EteeloErrorType.unauthorized => l10n.treasuryErrorUnauthorizedTitle,
        EteeloErrorType.forbidden => l10n.treasuryErrorForbiddenTitle,
        _ => l10n.treasuryErrorServerTitle,
      },
      message: switch (type) {
        EteeloErrorType.network => l10n.schoolTabletsErrorNetwork,
        EteeloErrorType.unauthorized => l10n.treasuryErrorUnauthorized,
        EteeloErrorType.forbidden => l10n.schoolTabletsErrorForbidden,
        _ => l10n.treasuryErrorServer,
      },
      primaryAction: treasuryErrorAction(
        context,
        type,
        onRetry: onRetry,
        prominent: true,
      ),
      incidentCodeLabel: type == EteeloErrorType.server && incident != null
          ? l10n.treasuryErrorIncident(incident)
          : null,
    );
  }
}
