import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouverture lente (Q4, §5) : carte et sections fantômes.
class DossierSkeleton extends StatelessWidget {
  const DossierSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: l10n.pdLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EteeloSkeletonBox(
            height: PdDim.photoHeight + PdDim.cardInset * 2,
            borderRadius: AppRadius.brCard,
          ),
          const SizedBox(height: PdDim.blockGap),
          EteeloListSkeleton(rowCount: 4, semanticsLabel: l10n.pdLoading),
        ],
      ),
    );
  }
}

/// Le dossier ne s'ouvre pas (§5) : réseau / 401 / 403 / 500 ; un 403 ne
/// propose jamais « Réessayer ».
class DossierErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;

  const DossierErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: EteeloErrorResult(
        type: type,
        fullWidthCard: false,
        title: l10n.pdLoadFailed,
        message: l10n.pdLoadFailedHint,
        primaryAction: type == EteeloErrorType.forbidden
            ? null
            : EteeloButton.primary(
                label: l10n.pdRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              ),
      ),
    );
  }
}
