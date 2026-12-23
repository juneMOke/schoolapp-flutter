import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_error_type.dart';
import 'package:school_app_flutter/features/documents/presentation/helpers/document_edition_label.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_preview.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/states/editique_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le numéro d'une pièce arrivée et son édition. Le numéro seul ne désigne
/// plus une pièce : une pièce réémise le garde, en édition suivante.
String? editiqueDocumentSubtitle(
  AppLocalizations l10n,
  EditiqueDocument? document,
) {
  final number = document?.documentNumber;
  return number == null
      ? null
      : withDocumentEdition(
          l10n,
          l10n.editiqueViewerDocumentNumberLabel(number),
          document?.edition,
        );
}

/// Le corps d'une visionneuse de pièce, piloté par l'état : attente, échec,
/// pages.
class EditiqueDocumentBody extends StatelessWidget {
  final EditiqueDocumentState state;
  final void Function(BuildContext blocContext) onRetry;
  final VoidCallback? onReconnect;

  const EditiqueDocumentBody({
    super.key,
    required this.state,
    required this.onRetry,
    this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case EditiqueDocumentStatus.initial:
      case EditiqueDocumentStatus.loading:
        return const _LoadingBody();
      case EditiqueDocumentStatus.failure:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingM),
          child: EditiqueResultsErrorState(
            type: state.errorType ?? EditiqueErrorType.server,
            canRetry: state.canRetry,
            onRetry: () => onRetry(context),
            onReconnect: onReconnect,
            serverDetail: state.serverDetail,
          ),
        );
      case EditiqueDocumentStatus.success:
        return EditiqueDocumentPreview(document: state.document!);
    }
  }
}

/// Gabarit de page pendant que le serveur produit la pièce.
///
/// Le rendu serveur précède le premier octet de la réponse : cette attente est
/// réellement perceptible, elle mérite une explication et non un simple
/// tourniquet.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.editiqueViewerLoadingTitle,
            style: AppTextStyles.bodyStrong.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          Text(
            l10n.editiqueViewerLoadingMessage,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          // `Flexible` et non une hauteur sèche : la modale est déjà plafonnée
          // à 88 % de la hauteur d'écran, et l'en-tête comme le pied prennent
          // leur part. Sur une tablette paysage barres système comprises, il
          // restait moins que la hauteur du gabarit et la colonne débordait.
          // En contrainte lâche, le gabarit prend la hauteur souhaitée quand
          // elle tient, et se réduit sinon.
          const Flexible(
            child: EteeloSkeletonBox(
              height: AppDimensions.documentViewerSkeletonHeight,
            ),
          ),
        ],
      ),
    );
  }
}
