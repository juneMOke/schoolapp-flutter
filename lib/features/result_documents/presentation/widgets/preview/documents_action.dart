import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_cta.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_notice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/preview/documents_progress_bar.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bas de l'aperçu : générer, suivre, puis ouvrir (R7).
class DocumentsAction extends StatelessWidget {
  final ResultDocumentChoice choice;
  final DocumentPreviewState preview;
  final DocumentGenerationState generation;

  /// Un document s'ouvre : les boutons d'ouverture attendent.
  final bool opening;
  final VoidCallback onGenerate;
  final ValueChanged<String> onOpen;
  final VoidCallback onHistory;

  const DocumentsAction({
    super.key,
    required this.choice,
    required this.preview,
    required this.generation,
    required this.opening,
    required this.onGenerate,
    required this.onOpen,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final g = generation;
    if (g.busy) return _running(l10n, g);
    // L'issue ne vaut que pour ce qui a été demandé : un autre choix rend le
    // bouton.
    final own = g.choice == choice;
    if (own && g.status == DocumentGenerationStatus.done && !g.blocked) {
      return _done(context, l10n, g);
    }
    final ready = preview.answers(choice);
    final existing = ready ? preview.preview?.existingId : null;
    if (existing != null) return _existing(context, l10n, existing);
    final failed = own && g.status == DocumentGenerationStatus.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (failed)
          DocumentsNotice(
            text: switch (g.document?.errorCode) {
              ResultDocument.interruptedCode => l10n.docErrorInterrupted,
              null when g.failure != null => DocumentsLook.failure(
                l10n,
                g.failure,
              ),
              _ => l10n.docErrorAny,
            },
          ),
        DocumentsCta(
          icon: Icons.print_outlined,
          label: preview.preview == null
              ? l10n.docGenerateAny
              : l10n.docGenerate(preview.preview!.pages),
          onPressed: ready && preview.preview!.pages > 0 ? onGenerate : null,
        ),
      ],
    );
  }

  Widget _running(AppLocalizations l10n, DocumentGenerationState g) {
    final d = g.document;
    final total = d?.classesTotal ?? 0;
    final other = g.blocked || (g.choice == null && d != null && !d.mine);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (other && d != null)
            Text(
              l10n.docRunningOther(
                '${DocumentsLook.title(l10n, d)} · ${d.scopeLabel}',
              ),
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.docRunning,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
              if (total > 0)
                Text(
                  l10n.docRunningCount(d!.classesDone, total),
                  style: AppTypography.rdCardNote.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          DocumentsProgressBar(
            value: total > 0 ? d!.classesDone / total : null,
          ),
          if (g.lost)
            Text(
              l10n.docRunningLost,
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _done(
    BuildContext context,
    AppLocalizations l10n,
    DocumentGenerationState g,
  ) => _ready(
    l10n,
    title: g.already ? l10n.docDoneAlready : l10n.docDone,
    see: l10n.docSee(g.document?.pages ?? 0),
    id: g.document!.id,
  );

  Widget _existing(BuildContext context, AppLocalizations l10n, String id) {
    final at = preview.preview?.existingAt;
    return _ready(
      l10n,
      title: at == null
          ? l10n.docDoneAlready
          : l10n.docAlready(ResultsFormat.longDay(context, at)),
      see: l10n.docReopen,
      id: id,
    );
  }

  Widget _ready(
    AppLocalizations l10n, {
    required String title,
    required String see,
    required String id,
  }) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.rdReadySoft,
      borderRadius: BorderRadius.circular(AppDimensions.docCtaRadius),
      border: Border.all(color: AppColors.rdReadyLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              ResultsPop(
                key: ValueKey(id),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: AppSpacing.stepCardHeaderH,
                  color: AppColors.rdReady,
                ),
              ),
              const SizedBox(width: AppDimensions.docCellGap),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: AppColors.rdReadyInk,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.docCellGap),
        ResultsBoardButton(
          icon: Icons.visibility_outlined,
          label: see,
          primary: true,
          onPressed: opening ? null : () => onOpen(id),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: onHistory,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.bleuArdoise,
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            textStyle: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          icon: const Icon(
            Icons.checklist_rounded,
            size: AppDimensions.rdTabIcon,
          ),
          label: Text(l10n.docSeeHistory),
        ),
      ],
    ),
  );
}
