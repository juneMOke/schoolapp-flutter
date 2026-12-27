import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/schools_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau et trois cartes, en attendant les vraies.
class SchoolsSkeleton extends StatelessWidget {
  const SchoolsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const EteeloSkeletonBox(height: 228, borderRadius: AppRadius.brCard),
      const SizedBox(height: MySchoolsDimensions.cardGap),
      SchoolsGrid(
        count: 3,
        itemBuilder: (_, _) => const EteeloSkeletonBox(
          height: 400,
          borderRadius: AppRadius.brCard,
        ),
      ),
    ],
  );
}

class SchoolsEmpty extends StatelessWidget {
  final bool isPlatform;

  /// « Nouvelle école », pour l'équipe ETEELO.
  final Widget? action;

  const SchoolsEmpty({super.key, required this.isPlatform, this.action});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      medallionIcon: Icons.domain_rounded,
      label: isPlatform ? l10n.msEmptyTeamTitle : l10n.msEmptyTitle,
      description: isPlatform ? l10n.msEmptyTeamBody : l10n.msEmptyBody,
      fullWidthCard: true,
      primaryAction: isPlatform ? action : const _SignOut(),
    );
  }
}

/// Un refus (403) ne propose jamais « Réessayer » : il ne changerait rien.
class SchoolsResultsErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const SchoolsResultsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    return EteeloErrorResult(
      type: type,
      title: switch (type) {
        EteeloErrorType.network => l10n.disciplinaryErrorNetworkTitle,
        EteeloErrorType.unauthorized => l10n.disciplinaryErrorUnauthorizedTitle,
        EteeloErrorType.forbidden => l10n.disciplinaryErrorForbiddenTitle,
        _ => l10n.disciplinaryErrorServerTitle,
      },
      message: switch (type) {
        EteeloErrorType.network => l10n.msErrorNetwork,
        EteeloErrorType.unauthorized => l10n.msErrorSession,
        EteeloErrorType.forbidden => l10n.msErrorForbidden,
        _ => l10n.msErrorServer,
      },
      primaryAction: switch (type) {
        EteeloErrorType.unauthorized ||
        EteeloErrorType.forbidden => const _SignOut(),
        _ => FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: Text(l10n.disciplinaryErrorRetry),
        ),
      },
    );
  }
}

class _SignOut extends StatelessWidget {
  const _SignOut();

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
    icon: const Icon(Icons.logout_rounded, size: 16),
    label: Text(AppLocalizations.of(context)!.msSignOut),
  );
}
