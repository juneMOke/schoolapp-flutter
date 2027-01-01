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

/// Les quatre erreurs du socle, avec les mots de la boutique (Q10) et leur
/// seule action : un accès refusé ne se réessaie jamais.
class ShopResultsErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback? onRetry;

  const ShopResultsErrorState({super.key, required this.failure, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    final incident = switch (failure) {
      final ApiErrorDetails details => details.incidentId?.trim() ?? '',
      _ => '',
    };
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.finDashErrorNetworkTitle,
        l10n.shopDashErrorNetwork,
      ),
      EteeloErrorType.unauthorized => (
        l10n.finDashErrorSessionTitle,
        l10n.shopDashErrorSession,
      ),
      EteeloErrorType.forbidden => (
        l10n.finDashErrorForbiddenTitle,
        l10n.shopDashErrorForbidden,
      ),
      EteeloErrorType.server || EteeloErrorType.unknown => (
        l10n.finDashErrorServerTitle,
        l10n.finDashErrorServerMessage,
      ),
    };
    final (String, IconData, VoidCallback)? action = switch (type) {
      EteeloErrorType.forbidden => (
        l10n.finDashErrorContactAdmin,
        Icons.mail_outline_rounded,
        () => launchUrl(Uri(scheme: 'mailto', path: AppConstants.supportEmail)),
      ),
      EteeloErrorType.unauthorized => (
        l10n.finDashErrorReconnect,
        Icons.lock_open_rounded,
        () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
      ),
      _ => switch (onRetry) {
        final retry? => (l10n.finDashErrorRetry, Icons.refresh_rounded, retry),
        null => null,
      },
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: action == null
          ? null
          : EteeloButton.primary(
              label: action.$1,
              icon: action.$2,
              onPressed: action.$3,
              fullWidth: false,
            ),
      incidentCodeLabel: type == EteeloErrorType.server && incident.isNotEmpty
          ? l10n.finDashErrorIncident(incident)
          : null,
      fullWidthCard: true,
    );
  }
}
