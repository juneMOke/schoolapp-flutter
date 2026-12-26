import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/components/grid/eteelo_grid_view.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Aucun agent sous ces filtres. Ce qu'on cherchait peut ne pas exister : la
/// recherche s'offre à la création, sous la même garde que « Nouvel agent ».
class HrFileNoMatch extends StatelessWidget {
  /// Les mots cherchés ; vide : seuls des filtres sont posés.
  final String text;
  final VoidCallback onClear;
  final VoidCallback onCreate;

  const HrFileNoMatch({
    super.key,
    required this.text,
    required this.onClear,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final searched = text.trim();
    return EteeloEmptyResult(
      label: l10n.staffEmptySearchTitle,
      description: searched.isEmpty
          ? l10n.hrFileNoMatch
          : l10n.hrFileNoMatchText(searched),
      medallionIcon: Icons.search_rounded,
      fullWidthCard: true,
      // Sans plancher de hauteur : il écarterait la carte de la barre.
      minHeight: 0,
      messageMaxWidth: AppDimensions.hrFileStateTextMax,
      primaryAction: EteeloButton.secondary(
        label: l10n.hrDashClearFilters,
        icon: Icons.close,
        onPressed: onClear,
        fullWidth: false,
      ),
      secondaryAction: searched.isEmpty
          ? null
          : PermissionGate.access(
              kStaffWriteAccess,
              child: EteeloButton.primary(
                label: l10n.staffActionCreateFromSearch,
                icon: Icons.person_add_alt,
                onPressed: onCreate,
                fullWidth: false,
              ),
            ),
    );
  }
}

/// Le fichier n'a personne : le premier agent se crée d'ici, même hors ligne.
class HrFileEmpty extends StatelessWidget {
  final VoidCallback onCreate;

  const HrFileEmpty({super.key, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.staffEmptyFileTitle,
      description: l10n.hrFileEmptyMessage,
      medallionIcon: Icons.groups_outlined,
      fullWidthCard: true,
      // Sans plancher de hauteur : il écarterait la carte de la barre.
      minHeight: 0,
      messageMaxWidth: AppDimensions.hrFileStateTextMax,
      primaryAction: PermissionGate.access(
        kStaffWriteAccess,
        child: EteeloButton.primary(
          label: l10n.staffActionAddFirst,
          icon: Icons.person_add_alt,
          onPressed: onCreate,
          fullWidth: false,
        ),
      ),
    );
  }
}

/// L'échec de la zone de résultats : jamais téléchargé, session expirée, accès
/// refusé (sans « Réessayer » : le refus est voulu), erreur avec son code.
class HrFileErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback onReconnect;

  const HrFileErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = this.failure;
    // La tablette ne lit pas sa base : ce n'est pas le serveur, on le dit.
    final local = failure is StorageFailure;
    final type = EteeloErrorType.fromFailure(failure);
    final incident = failure is ApiErrorDetails
        ? failure.incidentId?.trim() ?? ''
        : '';
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.staffErrorNetworkTitle,
        l10n.hrFileErrorNever,
      ),
      EteeloErrorType.unauthorized => (
        l10n.staffErrorUnauthorizedTitle,
        l10n.hrFileErrorSession,
      ),
      EteeloErrorType.forbidden => (
        l10n.staffErrorForbiddenTitle,
        l10n.hrFileErrorForbidden,
      ),
      _ when local => (l10n.staffErrorStorageTitle, l10n.staffErrorStorage),
      _ => (l10n.hrFileErrorServerTitle, l10n.hrFileErrorServer),
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      // Sans plancher de hauteur : il écarterait la carte de la barre.
      minHeight: 0,
      messageMaxWidth: AppDimensions.hrFileStateTextMax,
      message: message,
      primaryAction: switch (type) {
        EteeloErrorType.forbidden => null,
        EteeloErrorType.unauthorized => EteeloButton.primary(
          label: l10n.staffErrorReconnect,
          icon: Icons.login,
          onPressed: onReconnect,
          fullWidth: false,
        ),
        _ => EteeloButton.primary(
          label: l10n.staffErrorRetry,
          icon: Icons.refresh,
          onPressed: onRetry,
          fullWidth: false,
        ),
      },
      incidentCodeLabel: incident.isEmpty
          ? null
          : l10n.staffErrorIncidentCode(incident),
    );
  }
}

/// La première lecture, à la forme de l'affichage choisi : huit cartes ou huit
/// lignes.
class HrFileSkeleton extends StatelessWidget {
  final CollectionViewMode viewMode;

  const HrFileSkeleton({super.key, required this.viewMode});

  static const int _count = 8;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.hrFileLoading;
    if (viewMode == CollectionViewMode.list) {
      return EteeloListSkeleton(
        rowCount: _count,
        pillCount: 3,
        semanticsLabel: label,
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: EteeloGridView(
        padding: EdgeInsets.zero,
        minItemWidth: AppDimensions.staffCardMinWidth,
        itemCount: _count,
        itemBuilder: (_, _) => const _CardGhost(),
      ),
    );
  }
}

class _CardGhost extends StatelessWidget {
  const _CardGhost();

  static const double _line = 12;
  static const double _pill = 22;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            EteeloSkeletonBox(
              width: AppDimensions.hrFileCardAvatar,
              height: AppDimensions.hrFileCardAvatar,
              borderRadius: AppRadius.brPill,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  EteeloSkeletonBox(width: 104, height: _line),
                  EteeloSkeletonBox(width: 60, height: _line),
                  EteeloSkeletonBox(width: 52, height: _line),
                ],
              ),
            ),
            EteeloSkeletonBox(
              width: 72,
              height: _pill,
              borderRadius: AppRadius.brPill,
            ),
          ],
        ),
        EteeloSkeletonBox(height: _line),
        CustomPaint(
          size: Size(double.infinity, 1),
          painter: DashedLinePainter(color: AppColors.border),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            EteeloSkeletonBox(width: 92, height: _line),
            EteeloSkeletonBox(
              width: 72,
              height: _pill,
              borderRadius: AppRadius.brPill,
            ),
          ],
        ),
      ],
    ),
  );
}
