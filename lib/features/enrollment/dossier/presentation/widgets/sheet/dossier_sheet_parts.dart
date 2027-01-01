import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_error_type.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/states/editique_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cotes propres à la fenêtre de la fiche.
abstract final class PdSheetDim {
  /// Le médaillon de l'appareil photo du bandeau.
  static const double bannerIcon = 36;
  static const double bannerGlyph = 18;

  /// La page fantôme : bandeau sombre, cadre photo, lignes de champs.
  static const double ghostHeader = 200;
  static const double ghostPhotoWidth = 120;
  static const double ghostPhotoHeight = 150;
  static const double ghostLine = 12;
  static const double ghostTitleWidth = 150;
  static const int ghostRows = 4;
}

/// R13 : « Aucune photo pour cet élève… » posé AU-DESSUS de la page (Q12),
/// avec « Ajouter une photo » pour qui en a le droit. Sous 560, le bouton
/// passe sous le texte.
class DossierSheetPhotoBanner extends StatelessWidget {
  final VoidCallback? onAddPhoto;

  const DossierSheetPhotoBanner({super.key, this.onAddPhoto});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final add = onAddPhoto;
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.pdSheetNoPhotoLead,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.gestureWarn,
            ),
          ),
          const TextSpan(text: ' '),
          TextSpan(text: l10n.pdSheetNoPhotoBody),
        ],
      ),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
    final lead = Row(
      children: [
        Container(
          width: PdSheetDim.bannerIcon,
          height: PdSheetDim.bannerIcon,
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.photo_camera_outlined,
            size: PdSheetDim.bannerGlyph,
            color: AppColors.gestureWarn,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: text),
      ],
    );
    final button = add == null
        ? null
        : EteeloButton.secondary(
            label: l10n.pdSheetAddPhoto,
            icon: Icons.photo_camera_outlined,
            size: EteeloButtonSize.regular,
            fullWidth: false,
            onPressed: add,
          );
    return Container(
      key: const ValueKey('dossier-sheet-photo-banner'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.gestureWarnSoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          if (button == null) return lead;
          if (box.maxWidth >= AppBreakpoints.formGridTwoColMin) {
            return Row(
              children: [
                Expanded(child: lead),
                const SizedBox(width: AppSpacing.md),
                button,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              lead,
              const SizedBox(height: AppSpacing.sm),
              button,
            ],
          );
        },
      ),
    );
  }
}

/// §5 · Fiche · chargement : une page fantôme (bandeau sombre, cadre photo,
/// lignes de champs) ; le mouvement réduit est respecté par le socle.
class DossierSheetGhostPage extends StatelessWidget {
  const DossierSheetGhostPage({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: PdSheetDim.ghostHeader,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.bleuProfond,
            borderRadius: BorderRadius.vertical(top: AppRadius.lg),
          ),
          alignment: Alignment.topRight,
          child: const EteeloSkeletonBox(
            width: PdSheetDim.ghostPhotoWidth,
            height: PdSheetDim.ghostPhotoHeight,
          ),
        ),
        for (var i = 0; i < PdSheetDim.ghostRows; i++) ...[
          const SizedBox(height: AppSpacing.lg),
          const EteeloSkeletonBox(
            width: PdSheetDim.ghostTitleWidth,
            height: PdSheetDim.ghostLine,
          ),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(child: EteeloSkeletonBox(height: PdSheetDim.ghostLine)),
              SizedBox(width: AppSpacing.lg),
              Expanded(child: EteeloSkeletonBox(height: PdSheetDim.ghostLine)),
              SizedBox(width: AppSpacing.lg),
              Expanded(child: EteeloSkeletonBox(height: PdSheetDim.ghostLine)),
            ],
          ),
        ],
      ],
    ),
  );
}

/// §5 · Fiche : réseau « Pas de connexion » + Réessayer (texte du §7, Q12) ;
/// 403 « Contacter l'administrateur » seul ; 401 et 500 : l'anatomie de
/// l'éditique, qui seule sait quand un rejeu est sans risque.
class DossierSheetError extends StatelessWidget {
  final EditiqueErrorType type;
  final bool canRetry;
  final VoidCallback onRetry;
  final VoidCallback? onReconnect;
  final String? serverDetail;

  const DossierSheetError({
    super.key,
    required this.type,
    required this.canRetry,
    required this.onRetry,
    this.onReconnect,
    this.serverDetail,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Widget body = switch (type) {
      EditiqueErrorType.network => EteeloErrorResult(
        type: EteeloErrorType.network,
        title: l10n.editiqueErrorNetworkTitle,
        message: l10n.pdSheetNetworkMessage,
        primaryAction: canRetry
            ? EteeloButton.primary(
                label: l10n.pdRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              )
            : null,
        autofocusPrimaryAction: canRetry,
        fullWidthCard: true,
      ),
      EditiqueErrorType.forbidden => EteeloErrorResult(
        type: EteeloErrorType.forbidden,
        title: l10n.editiqueErrorForbiddenTitle,
        message: l10n.pdSheetForbiddenMessage,
        primaryAction: EteeloButton.primary(
          label: l10n.pdContactAdmin,
          icon: Icons.support_outlined,
          fullWidth: false,
          onPressed: contactSupport,
        ),
        fullWidthCard: true,
      ),
      _ => EditiqueResultsErrorState(
        type: type,
        canRetry: canRetry,
        onRetry: onRetry,
        onReconnect: onReconnect,
        serverDetail: serverDetail,
      ),
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: body,
    );
  }
}
