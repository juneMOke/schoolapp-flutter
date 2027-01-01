import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_failure_text.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_error_action.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'échec d'un document de la liste, dans la visionneuse (règle 10) : les
/// quatre types partagés, un 403 sans « Réessayer » ; le rendu déjà en cours
/// (429) invite à patienter ; le lot de fiches refusé nomme ses dossiers et
/// ne propose pas de relancer à l'identique.
class FirstEnrollmentDocumentError extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  /// Les noms des dossiers d'un lot refusé, pour les dire.
  final String Function(List<String> enrollmentIds)? namesOf;

  const FirstEnrollmentDocumentError({
    super.key,
    required this.failure,
    required this.onRetry,
    this.namesOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = this.failure;
    if (failure is EnrollmentSheetsRefusedFailure) {
      return EteeloErrorResult(
        type: EteeloErrorType.unknown,
        title: l10n.feDocRefusedTitle,
        message: l10n.feDocRefusedBody(
          namesOf?.call(failure.enrollmentIds) ??
              failure.enrollmentIds.length.toString(),
        ),
      );
    }
    if (failure is TooManyRequestsFailure) {
      return EteeloErrorResult(
        type: EteeloErrorType.server,
        title: l10n.feDocBusyTitle,
        message: l10n.feDocBusy,
        primaryAction: treasuryErrorAction(
          context,
          EteeloErrorType.server,
          onRetry: onRetry,
          prominent: true,
        ),
      );
    }
    final type = EteeloErrorType.fromFailure(failure);
    final incident = treasuryIncidentOf(failure);
    return EteeloErrorResult(
      type: type,
      title: switch (type) {
        EteeloErrorType.network => l10n.feDocNetworkTitle,
        EteeloErrorType.unauthorized => l10n.feDocUnauthorizedTitle,
        EteeloErrorType.forbidden => l10n.feDocForbiddenTitle,
        _ => l10n.feDocServerTitle,
      },
      message: switch (type) {
        EteeloErrorType.network => l10n.feDocNetwork,
        EteeloErrorType.unauthorized => l10n.feDocUnauthorized,
        EteeloErrorType.forbidden => l10n.feDocForbidden,
        _ => l10n.feDocServer,
      },
      primaryAction: treasuryErrorAction(
        context,
        type,
        onRetry: onRetry,
        prominent: true,
      ),
      incidentCodeLabel: type == EteeloErrorType.server && incident != null
          ? l10n.feDocIncident(incident)
          : null,
    );
  }
}
