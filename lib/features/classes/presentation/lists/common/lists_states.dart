import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// La première lecture, à la forme de l'accueil.
class ListsSkeleton extends StatelessWidget {
  const ListsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      EteeloSkeletonBox(height: AppDimensions.clsListTeacherList),
      EteeloSkeletonBox(height: AppDimensions.clsListFinderHeight),
      _Rows(),
    ],
  );
}

class _Rows extends StatelessWidget {
  const _Rows();

  @override
  Widget build(BuildContext context) => EteeloListSkeleton(
    rowCount: 6,
    semanticsLabel: AppLocalizations.of(context)!.clsListLoading,
  );
}

/// L'école n'a pas de classe, ou aucune n'est confiée à cet enseignant.
class ListsEmpty extends StatelessWidget {
  final bool ownClassesOnly;

  const ListsEmpty({super.key, required this.ownClassesOnly});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: ownClassesOnly ? l10n.clsListEmptyOwn : l10n.clsListEmptyTitle,
      description: ownClassesOnly ? null : l10n.clsListEmptyBody,
      medallionIcon: Icons.groups_outlined,
      fullWidthCard: true,
      minHeight: 0,
    );
  }
}

/// Les listes n'ont pas pu se lire. Un refus ne se réessaie pas : il se règle
/// avec l'administrateur.
class ListsErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback onReconnect;

  const ListsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = this.failure;
    final type = EteeloErrorType.fromFailure(failure);
    final incident = failure is ApiErrorDetails
        ? failure.incidentId?.trim() ?? ''
        : '';
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.clsListErrNetworkTitle,
        l10n.clsListErrNetworkBody,
      ),
      EteeloErrorType.unauthorized => (
        l10n.clsListErrSessionTitle,
        l10n.clsListErrSessionBody,
      ),
      EteeloErrorType.forbidden => (
        l10n.clsListErrDeniedTitle,
        l10n.clsListErrDeniedBody,
      ),
      _ => (l10n.clsListErrServerTitle, l10n.clsListErrServerBody),
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      minHeight: 0,
      incidentCodeLabel: incident.isEmpty
          ? null
          : l10n.clsListErrIncident(incident),
      primaryAction: switch (type) {
        EteeloErrorType.forbidden => KubaButton(
          label: l10n.clsListContactAdmin,
          icon: Icons.mail_outline,
          onPressed: () =>
              launchUrl(Uri(scheme: 'mailto', path: AppConstants.supportEmail)),
        ),
        EteeloErrorType.unauthorized => KubaButton(
          label: l10n.clsListReconnect,
          icon: Icons.login,
          onPressed: onReconnect,
        ),
        _ => KubaButton(
          label: l10n.clsListRetry,
          icon: Icons.refresh,
          onPressed: onRetry,
        ),
      },
    );
  }
}
