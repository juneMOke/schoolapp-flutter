import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/levels_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les niveaux n'ont pas pu se lire (règle n°10).
class DistributionErrorState extends StatelessWidget {
  final EteeloErrorType type;
  final VoidCallback onRetry;

  const DistributionErrorState({
    super.key,
    required this.type,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloErrorResult(
      type: type,
      title: switch (type) {
        EteeloErrorType.network => l10n.staffErrorNetworkTitle,
        EteeloErrorType.unauthorized => l10n.staffErrorUnauthorizedTitle,
        EteeloErrorType.forbidden => l10n.staffErrorForbiddenTitle,
        _ => l10n.hrDashboardErrorServerTitle,
      },
      message: switch (type) {
        EteeloErrorType.network => l10n.clsRepErrorNetwork,
        EteeloErrorType.unauthorized => l10n.clsRepErrorSession,
        EteeloErrorType.forbidden => l10n.clsRepErrorForbidden,
        _ => l10n.clsRepErrorServer,
      },
      primaryAction: switch (type) {
        EteeloErrorType.forbidden => null,
        EteeloErrorType.unauthorized => EteeloButton.primary(
          label: l10n.staffErrorReconnect,
          icon: Icons.login,
          fullWidth: false,
          onPressed: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
        ),
        _ => EteeloButton.primary(
          label: l10n.staffErrorRetry,
          icon: Icons.refresh,
          fullWidth: false,
          onPressed: onRetry,
        ),
      },
    );
  }
}

/// Un message vide avec une seule sortie.
class DistributionEmptyState extends StatelessWidget {
  final String title;
  final String text;
  final VoidCallback? onBack;

  const DistributionEmptyState({
    super.key,
    required this.title,
    required this.text,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) => EteeloEmptyResult(
    label: title,
    description: text,
    medallionIcon: Icons.grid_view_rounded,
    fullWidthCard: true,
    primaryAction: onBack == null
        ? null
        : KubaButton(
            label: AppLocalizations.of(context)!.clsRepBack,
            icon: Icons.arrow_back_rounded,
            tone: KubaButtonTone.outline,
            height: AppDimensions.minTouchTarget,
            onPressed: onBack,
          ),
  );
}

class DistributionSkeleton extends StatelessWidget {
  static const _cards = 6;

  const DistributionSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.clsRepLoading,
    child: LevelGrid(
      children: [
        for (var i = 0; i < _cards; i++)
          const EteeloSkeletonBox(
            height: AppDimensions.clsRepSkeletonCard,
            borderRadius: AppRadius.brLg,
          ),
      ],
    ),
  );
}
