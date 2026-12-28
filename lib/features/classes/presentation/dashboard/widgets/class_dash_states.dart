import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les panneaux en attente, à la place des blocs.
class ClassDashSkeleton extends StatelessWidget {
  const ClassDashSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: AppLocalizations.of(context)!.clsDashLoading,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _GhostPanel(height: AppDimensions.clsDashSkeletonBlock),
        _GhostPanel(height: AppDimensions.clsDashSkeletonBlockTall),
      ],
    ),
  );
}

class _GhostPanel extends StatelessWidget {
  final double height;

  const _GhostPanel({required this.height});

  static const _titleShare = 0.3;

  @override
  Widget build(BuildContext context) => Container(
    decoration: ResultsPanel.decoration(),
    padding: const EdgeInsets.all(AppSpacing.sectionGap),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gridGap,
      children: [
        const FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: _titleShare,
          child: EteeloSkeletonBox(height: AppSpacing.gridGap),
        ),
        EteeloSkeletonBox(height: height),
      ],
    ),
  );
}

class ClassDashEmpty extends StatelessWidget {
  const ClassDashEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.clsDashEmptyTitle,
      description: l10n.clsDashEmptyBody,
      medallionIcon: Icons.grid_view_outlined,
    );
  }
}

/// L'erreur de la page. Un refus propose d'écrire à l'administrateur, jamais
/// de réessayer ; une session expirée, de se reconnecter.
class ClassDashErrorState extends StatelessWidget {
  final EteeloErrorType type;
  final Failure? failure;
  final VoidCallback onRetry;

  const ClassDashErrorState({
    super.key,
    required this.type,
    required this.onRetry,
    this.failure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final incident = switch (failure) {
      final ApiErrorDetails details => details.incidentId?.trim() ?? '',
      _ => '',
    };
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.clsDashErrorNetworkTitle,
        l10n.clsDashErrorNetwork,
      ),
      EteeloErrorType.unauthorized => (
        l10n.clsDashErrorUnauthorizedTitle,
        l10n.clsDashErrorUnauthorized,
      ),
      EteeloErrorType.forbidden => (
        l10n.clsDashErrorForbiddenTitle,
        l10n.clsDashErrorForbidden,
      ),
      _ => (l10n.clsDashErrorServerTitle, l10n.clsDashErrorServer),
    };
    final (label, icon, action) = switch (type) {
      EteeloErrorType.unauthorized => (
        l10n.clsDashReconnect,
        Icons.login,
        () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
      ),
      EteeloErrorType.forbidden => (
        l10n.clsDashContactAdmin,
        Icons.support_outlined,
        contactSupport,
      ),
      _ => (l10n.clsDashRetry, Icons.refresh, onRetry),
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      primaryAction: EteeloButton.primary(
        label: label,
        icon: icon,
        onPressed: action,
        fullWidth: false,
      ),
      incidentCodeLabel: type == EteeloErrorType.server && incident.isNotEmpty
          ? l10n.clsDashIncident(incident)
          : null,
    );
  }
}
