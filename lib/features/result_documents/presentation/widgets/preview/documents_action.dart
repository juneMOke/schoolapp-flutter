import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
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
    final own = _own;
    if (own && g.status == DocumentGenerationStatus.done && !g.blocked) {
      return _done(context, l10n, g);
    }
    final ready = preview.answers(choice);
    final existing = ready ? preview.preview?.existingId : null;
    if (existing != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          ?_outcome(l10n, ResultsUnitScope.of(context)),
          _existing(context, l10n, existing),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ?_outcome(l10n, ResultsUnitScope.of(context)),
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

  /// La génération suivie est celle du choix à l'écran.
  bool get _own => (generation.choice ?? generation.document?.choice) == choice;

  /// Ce que la génération produit : « Bulletins · 2ème trimestre · 7e A ».
  String _name(AppLocalizations l10n) {
    final d = generation.document;
    if (d != null) return '${DocumentsLook.title(l10n, d)} · ${d.scopeLabel}';
    return DocumentsLook.label(l10n, (generation.choice ?? choice).kind);
  }

  /// L'issue de la dernière génération, à dire au-dessus du bouton. Celle
  /// d'un autre choix porte son nom ; celle d'un autre poste ne se dit que si
  /// elle retenait la nôtre.
  Widget? _outcome(AppLocalizations l10n, String unit) {
    final g = generation;
    final d = g.document;
    if (g.status == DocumentGenerationStatus.idle) return null;
    if (g.blocked && d != null) {
      return Semantics(
        liveRegion: true,
        child: Text(
          l10n.docOtherFinished,
          style: AppTypography.rdCardNote.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }
    if (g.choice == null && !(d?.mine ?? false)) return null;
    if (g.status == DocumentGenerationStatus.done) {
      if (_own || d == null) return null;
      return _ready(
        l10n,
        title: l10n.docDoneOther(_name(l10n)),
        see: l10n.docSee(d.pages),
        id: d.id,
        primary: false,
      );
    }
    final reason = switch (d?.errorCode) {
      ResultDocument.interruptedCode => l10n.docErrorInterrupted,
      null when g.failure != null => DocumentsLook.failure(
        l10n,
        g.failure,
        unit,
      ),
      _ => l10n.docErrorAny,
    };
    return DocumentsNotice(
      text: _own ? reason : l10n.docOutcomeOther(_name(l10n), reason),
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
          if (other && d != null || !_own)
            Text(
              other && d != null
                  ? l10n.docRunningOther(_name(l10n))
                  : l10n.docRunningThis(_name(l10n)),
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
    bool primary = true,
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
          primary: primary,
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
