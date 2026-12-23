import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// L'erreur d'une zone du tableau de bord des finances (§5), sur l'anatomie
/// partagée. Quatre familles, quatre gestes :
///  - réseau → Réessayer ;
///  - 401 (`InvalidCredentialsFailure`) → Se reconnecter ;
///  - 403 (`UnauthorizedFailure`) → « Contacter l'administrateur » seul, avec
///    le texte propre aux finances (Q10) ; jamais « Réessayer » ;
///  - 500 → Réessayer + code d'incident.
class FinDashResultsErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback? onRetry;

  const FinDashResultsErrorState({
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
        l10n.finDashErrorNetworkTitle,
        l10n.finDashErrorNetworkMessage,
      ),
      EteeloErrorType.unauthorized => (
        l10n.finDashErrorSessionTitle,
        l10n.finDashErrorSessionMessage,
      ),
      EteeloErrorType.forbidden => (
        l10n.finDashErrorForbiddenTitle,
        l10n.finDashErrorForbiddenMessage,
      ),
      EteeloErrorType.server || EteeloErrorType.unknown => (
        l10n.finDashErrorServerTitle,
        l10n.finDashErrorServerMessage,
      ),
    };
    final Widget? action = switch (type) {
      EteeloErrorType.forbidden => EteeloButton.primary(
        label: l10n.finDashErrorContactAdmin,
        icon: Icons.mail_outline_rounded,
        onPressed: () =>
            launchUrl(Uri(scheme: 'mailto', path: AppConstants.supportEmail)),
        fullWidth: false,
      ),
      EteeloErrorType.unauthorized => EteeloButton.primary(
        label: l10n.finDashErrorReconnect,
        icon: Icons.lock_open_rounded,
        onPressed: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
        fullWidth: false,
      ),
      _ =>
        onRetry == null
            ? null
            : EteeloButton.primary(
                label: l10n.finDashErrorRetry,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
                fullWidth: false,
              ),
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: action,
      incidentCodeLabel:
          type == EteeloErrorType.server &&
              incident != null &&
              incident.trim().isNotEmpty
          ? l10n.finDashErrorIncident(incident)
          : null,
      fullWidthCard: true,
    );
  }
}
