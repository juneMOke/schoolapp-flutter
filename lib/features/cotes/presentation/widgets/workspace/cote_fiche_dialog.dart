import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_labels.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/fiche_centralisatrice_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Choisit une fiche centralisatrice (l'étape affichée pour toute la classe ;
/// ou vierge ou remplie, un cours ou tous), la fait composer par le serveur, puis l'ouvre dans la visionneuse.
Future<void> showCoteFicheDialog(
  BuildContext context, {
  required String classroomId,
  required CoteClasse classe,
  CoteStep? step,
  bool unsent = false,
}) async {
  final size = MediaQuery.sizeOf(context);
  final document = await showEteeloAdaptiveDialog<PrintableDocument>(
    context: context,
    builder: (_) => BlocProvider<FicheCentralisatriceCubit>(
      create: (_) => GetIt.instance<FicheCentralisatriceCubit>(),
      child: EteeloAdaptiveDialog(
        borderRadius: AppRadius.brLg,
        clipBehavior: Clip.antiAlias,
        maxWidth: AppDimensions.coursReleveModalMaxWidth,
        maxHeight: size.height * AppDimensions.dialogMaxHeightRatio,
        child: _FicheContent(
          classroomId: classroomId,
          classe: classe,
          step: step,
          unsent: unsent,
        ),
      ),
    ),
  );
  if (document == null || !context.mounted) return;
  await showEteeloDocumentViewer(
    context,
    title: AppLocalizations.of(context)!.coteFicheAction,
    document: document,
  );
}

class _FicheContent extends StatefulWidget {
  final String classroomId;
  final CoteClasse classe;

  /// L'étape affichée ; `null` : aucune à imprimer.
  final CoteStep? step;

  /// Des notes attendent encore d'être envoyées : la fiche remplie ne les
  /// contiendra pas.
  final bool unsent;

  const _FicheContent({
    required this.classroomId,
    required this.classe,
    required this.step,
    required this.unsent,
  });

  @override
  State<_FicheContent> createState() => _FicheContentState();
}

class _FicheContentState extends State<_FicheContent> {
  bool _vierge = true;

  FicheRequest _fiche(String? coursId) => FicheRequest(
    classroomId: widget.classroomId,
    coursId: coursId,
    vierge: _vierge,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final step = widget.step;
    return BlocConsumer<FicheCentralisatriceCubit, FicheCentralisatriceState>(
      listenWhen: (previous, current) =>
          current.document != null && previous.document != current.document,
      listener: (context, state) => Navigator.of(context).pop(state.document),
      builder: (context, state) => EteeloDialogBody(
        minPinnedHeight: AppDimensions.coteFicheDialogPinnedMin,
        header: _Header(title: l10n.coteFicheAction),
        bodyPadding: const EdgeInsets.all(AppSpacing.lg),
        footer: const [],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (step != null) ...[
              _tile(
                state,
                FicheRequest.etape(
                  classroomId: widget.classroomId,
                  etape: (colonneId: step.id, examen: step.isExam),
                ),
                l10n.coteFicheStage(
                  CoteStepLabels.long(l10n, widget.classe, step),
                ),
                Icons.grid_on_outlined,
              ),
              const Divider(height: AppSpacing.lg, color: AppColors.border),
            ],
            SegmentedTabFilter<bool>(
              expand: true,
              selected: _vierge,
              onSelected: (value) => setState(() => _vierge = value),
              options: [
                SegmentedTabOption(
                  label: l10n.coteFicheBlankShort,
                  value: true,
                ),
                SegmentedTabOption(
                  label: l10n.coteFicheFilledShort,
                  value: false,
                ),
              ],
            ),
            if (widget.unsent && (step != null || !_vierge)) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.coteFichesUnsent,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (state.error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                // Un refus de droit ne s'arrange pas en réessayant.
                switch ((state.refusal, state.error)) {
                  (FicheRefusal.noCourse, _) => l10n.coteFicheNoCourse,
                  (FicheRefusal.noExam, _) => l10n.coteFicheNoExam(
                    ResultsUnitScope.word(stages: widget.classe.unite.parEtape),
                  ),
                  (FicheRefusal.noStudent, _) => l10n.coteFicheNoStudent,
                  (FicheRefusal.noGrid, _) => l10n.coteFicheNoGrid,
                  (_, ResultatsErrorType.forbidden) =>
                    l10n.resultatsDocumentForbidden,
                  (_, ResultatsErrorType.busy) => l10n.resultatsDocumentBusy,
                  _ => l10n.coteFicheFailed,
                },
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _tile(
              state,
              _fiche(null),
              _vierge ? l10n.coteFichesClassBlank : l10n.coteFichesClassFilled,
              Icons.library_books_outlined,
            ),
            const Divider(height: AppSpacing.md, color: AppColors.border),
            for (final cours in widget.classe.allCours)
              _tile(
                state,
                _fiche(cours.coursId),
                cours.branche,
                Icons.description_outlined,
              ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    FicheCentralisatriceState state,
    FicheRequest request,
    String label,
    IconData icon,
  ) {
    final busy = state.busy;
    final mine = busy == request;
    return ListTile(
      minTileHeight: AppDimensions.minTouchTarget,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.bleuArdoise),
      title: Text(label, style: AppTypography.bodyMedium),
      trailing: mine
          ? const SizedBox.square(
              dimension: AppDimensions.coteFicheBusyIndicator,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.chevron_right_rounded),
      enabled: busy == null,
      onTap: () => context.read<FicheCentralisatriceCubit>().request(request),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;

  const _Header({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.sm,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.bleuProfond,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
