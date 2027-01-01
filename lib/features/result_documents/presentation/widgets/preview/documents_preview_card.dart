import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_step_card.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_notice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_preview_head.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_preview_status.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu (R6) : ce qui sortira — classes, élèves, pages —, ce qui est
/// provisoire et pourquoi, les options, puis la génération.
class DocumentsPreviewCard extends StatelessWidget {
  final ResultDocumentChoice choice;

  /// « Toute l'école · 2ème trimestre ».
  final String subtitle;
  final DocumentPreviewState state;
  final ValueChanged<ResultDocumentChoice> onChanged;
  final VoidCallback onRetry;

  /// Le bas de la carte : bouton, avancement ou « Prêt ».
  final Widget action;

  /// D'où part l'icône d'un document généré.
  final GlobalKey iconKey;

  const DocumentsPreviewCard({
    super.key,
    required this.choice,
    required this.subtitle,
    required this.state,
    required this.onChanged,
    required this.onRetry,
    required this.action,
    required this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preview = state.preview;
    final failure = state.failure;
    final several =
        choice.kind != ResultDocumentKind.prix && (preview?.classes ?? 0) > 1;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: documentsCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DocumentsPreviewHead(
            kind: choice.kind,
            subtitle: subtitle,
            preview: preview,
            iconKey: iconKey,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                if (failure != null)
                  DocumentsNotice(
                    text: DocumentsLook.failure(
                      l10n,
                      failure,
                      ResultsUnitScope.of(context),
                    ),
                    action: failure is UnauthorizedFailure ? null : onRetry,
                    actionLabel: l10n.docRetry,
                  )
                else if (preview != null)
                  DocumentsPreviewStatus(preview: preview)
                else if (state.loading)
                  const EteeloSkeletonBox(
                    height: AppDimensions.docStateBox + AppSpacing.xl,
                    borderRadius: AppRadius.brMd,
                  ),
                if (choice.kind.perStudent &&
                    choice.scope != ResultDocumentScope.student)
                  _option<ResultDocumentOrder>(
                    l10n.docOrder,
                    choice.order,
                    [
                      (ResultDocumentOrder.rank, l10n.docOrderRank),
                      (ResultDocumentOrder.alphabetical, l10n.docOrderAlpha),
                    ],
                    (v) => onChanged(choice.copyWith(order: v)),
                  ),
                if (several)
                  _option<ResultDocumentPacking>(
                    l10n.docFile,
                    choice.packing,
                    [
                      (ResultDocumentPacking.single, l10n.docFileSingle),
                      (
                        ResultDocumentPacking.perClassroom,
                        l10n.docFilePerClass,
                      ),
                    ],
                    (v) => onChanged(choice.copyWith(packing: v)),
                  ),
                action,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option<V>(
    String label,
    V value,
    List<(V, String)> items,
    ValueChanged<V> onChanged,
  ) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: AppTypography.resultsBannerControl.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.tight - 1),
        // Le rail prend toute la largeur, ses choix celle de leur texte.
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.rdNeutralSoft,
            borderRadius: AppRadius.brMd,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: ResultsBoardSegments<V>(
              value: value,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    ),
  );
}
