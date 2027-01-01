import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/editor_identity.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/editor_price.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/editor_stock.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Créer ou modifier un article, le retirer ou le remettre en vente (R9, R10).
/// Rend l'identifiant de l'article touché, ou `null`.
class ArticleEditorPopin extends StatelessWidget {
  final AcademicYearContext year;

  const ArticleEditorPopin({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ArticleEditorCubit, ArticleEditorState>(
      builder: (context, s) {
        final cubit = context.read<ArticleEditorCubit>();
        final article = cubit.request.article;
        final locked = s.status != ArticleEditorStatus.editing;
        return KubaPopin(
          overtitle: l10n.boutiqueStockPopinOvertitle,
          title: article == null
              ? l10n.boutiqueStockEditorNew
              : l10n.boutiqueStockEditorEdit(article.label),
          head: [
            PopinIntro(
              article == null
                  ? l10n.boutiqueStockEditorNewIntro
                  : l10n.boutiqueStockEditorEditIntro,
            ),
          ],
          width: AppDimensions.boutiqueStockEditorPopin,
          locked: locked,
          unsaved: cubit.unsaved,
          onSubmit: cubit.canSave ? cubit.save : null,
          overlay: !s.done
              ? null
              : EtConfirmOverlay(
                  label: switch (s.status) {
                    ArticleEditorStatus.created => l10n.boutiqueStockCreated,
                    ArticleEditorStatus.retired =>
                      l10n.boutiqueStockRetiredDone,
                    ArticleEditorStatus.restored =>
                      l10n.boutiqueStockRestoredDone,
                    _ => l10n.boutiqueStockUpdated,
                  },
                  sub: s.label.trim(),
                  onDone: () => Navigator.of(context).pop(cubit.savedId),
                ),
          body: AbsorbPointer(
            absorbing: locked,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                EditorIdentity(cubit: cubit),
                EditorPrice(cubit: cubit, year: year),
                EditorStock(cubit: cubit),
                if (s.failure case final f?) PopinFailure(f),
              ],
            ),
          ),
          foot: _foot(context, l10n, cubit, s),
        );
      },
    );
  }

  Widget _foot(
    BuildContext context,
    AppLocalizations l10n,
    ArticleEditorCubit cubit,
    ArticleEditorState s,
  ) {
    final article = cubit.request.article;
    final locked = s.status != ArticleEditorStatus.editing;
    final missing = [
      for (final m in cubit.missing)
        switch (m) {
          ArticleMissing.label => l10n.boutiqueStockMissingLabel,
          ArticleMissing.price => l10n.boutiqueStockMissingPrice,
        },
    ];
    final save = KubaButton(
      label: article == null
          ? l10n.boutiqueStockCreate
          : l10n.boutiqueStockSave,
      icon: Icons.check_rounded,
      tone: KubaButtonTone.secondary,
      busy: s.status == ArticleEditorStatus.saving,
      onPressed: cubit.canSave ? cubit.save : null,
    );
    return Wrap(
      alignment: article == null
          ? WrapAlignment.end
          : WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (article != null)
          article.active
              ? KubaButton(
                  label: l10n.boutiqueStockRetire,
                  icon: Icons.visibility_off_outlined,
                  tone: KubaButtonTone.caution,
                  onPressed: locked ? null : cubit.retire,
                )
              : KubaButton(
                  label: l10n.boutiqueStockRestore,
                  icon: Icons.visibility_outlined,
                  tone: KubaButtonTone.outline,
                  onPressed: locked ? null : cubit.restore,
                ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            KubaButton(
              label: l10n.boutiqueStockCancel,
              tone: KubaButtonTone.outline,
              onPressed: locked ? null : () => Navigator.of(context).maybePop(),
            ),
            missing.isEmpty
                ? save
                : Tooltip(
                    message: l10n.boutiqueStockMissing(missing.join(', ')),
                    triggerMode: TooltipTriggerMode.tap,
                    child: save,
                  ),
          ],
        ),
      ],
    );
  }
}
