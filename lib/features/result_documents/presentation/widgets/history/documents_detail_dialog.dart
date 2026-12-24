import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum DocumentsDetailAction { open, regenerate, origin }

/// Une génération en détail (R11), et ce qu'on peut en faire.
class DocumentsDetailDialog extends StatelessWidget {
  final ResultDocument document;

  const DocumentsDetailDialog({super.key, required this.document});

  static Future<DocumentsDetailAction?> show(
    BuildContext context,
    ResultDocument document,
  ) => ResultsBoardDialog.show(
    context,
    (_) => DocumentsDetailDialog(document: document),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = document;
    final kind = d.choice.kind;
    final day = d.generatedAt == null
        ? '—'
        : ResultsFormat.longDay(context, d.generatedAt!);
    final note = switch (d) {
      ResultDocument(errorMessage: final message?)
          when d.status == ResultDocumentStatus.failed =>
        message,
      ResultDocument(value: ResultDocumentValue.outdated) =>
        l10n.docOutdatedNote(ResultsUnitScope.of(context)),
      ResultDocument(fromScreen: true) => l10n.docScreenNote,
      ResultDocument(
        filesAvailable: false,
        status: ResultDocumentStatus.done,
      ) =>
        l10n.docExpiredNote,
      _ => null,
    };
    return ResultsBoardDialog(
      width: AppDimensions.docDetailWidth,
      eyebrow: l10n.docDetailEyebrow(day),
      title: DocumentsLook.label(l10n, kind),
      subtitle: [d.scopeLabel, ?d.cibleLabel].join(' · '),
      tint: kind == ResultDocumentKind.bulletins
          ? null
          : DocumentsLook.ink(kind),
      leading: Container(
        width: AppDimensions.docDetailIcon,
        height: AppDimensions.docDetailIcon,
        decoration: const BoxDecoration(
          color: AppColors.kubaBannerTile,
          borderRadius: AppRadius.brLg,
        ),
        child: Icon(
          DocumentsLook.icon(kind),
          size: AppSpacing.xl,
          color: AppColors.orDoux,
        ),
      ),
      footer: _footer(context, l10n),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.rdTabPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  _figure(l10n.docDetailClasses, d.classes),
                  _figure(l10n.docDetailStudents, d.students),
                  // Un tableur n'a pas de pages.
                  _figure(
                    l10n.docDetailPages,
                    d.isSpreadsheet ? null : d.pages,
                  ),
                ],
              ),
            ),
            _facts(context, l10n, day),
            if (note != null)
              Text(
                note,
                style: AppTypography.resultsBannerText.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static final _box = BoxDecoration(
    color: AppColors.surfaceRaised,
    borderRadius: BorderRadius.circular(AppDimensions.rdTileRadius),
    border: Border.all(color: AppColors.docCardLine),
  );

  Widget _figure(String label, int? value) => Expanded(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: _box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
            FittedBox(
              child: Text(
                value == null ? '—' : '$value',
                style: AppTypography.titleLarge.copyWith(
                  fontSize: AppSpacing.stepCardHeaderV,
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _facts(BuildContext context, AppLocalizations l10n, String day) {
    final d = document;
    final (status, ink) = switch (d) {
      ResultDocument(status: ResultDocumentStatus.failed) => (
        l10n.docFailed,
        AppColors.rdLateInk,
      ),
      ResultDocument(status: ResultDocumentStatus.running) => (
        l10n.docInProgress,
        AppColors.rdNeutralInk,
      ),
      ResultDocument(value: ResultDocumentValue.definitive) => (
        l10n.docFinal,
        AppColors.rdReadyInk,
      ),
      ResultDocument(value: ResultDocumentValue.outdated) => (
        l10n.docOutdated,
        AppColors.rdAlmostInk,
      ),
      _ => (l10n.docProvisionalMark, AppColors.rdAlmostInk),
    };
    final author = d.mine ? l10n.docYou : d.generatedBy ?? '—';
    final rows = [
      (l10n.docDetailStatus, status, ink),
      (l10n.docDetailBy, l10n.docDetailByValue(author, day), null),
      (
        l10n.docDetailContent,
        DocumentsLook.note(l10n, d.choice.kind, ResultsUnitScope.of(context)),
        null,
      ),
      if (d.partial case final part?) (l10n.docDetailPart, part, null),
      (
        l10n.docDetailFrom,
        [
          d.fromScreen ? l10n.docDetailFromScreen : l10n.docDetailFromHere,
          if (d.replaced) l10n.docDetailReplaced,
        ].join(' · '),
        null,
      ),
    ];
    final style = AppTypography.resultsBannerText.copyWith(height: 1.3);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdTilePad,
        vertical: AppDimensions.rdFilterPad,
      ),
      decoration: _box,
      child: Column(
        spacing: AppDimensions.rdDotSmall,
        children: [
          for (final (label, value, color) in rows)
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width:
                        AppDimensions.docDetailLabel *
                        MediaQuery.textScalerOf(context).scale(1),
                    child: Text(
                      label,
                      style: style.copyWith(color: AppColors.textMuted),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: style.copyWith(
                        color: color ?? AppColors.textPrimary,
                        fontWeight: color == null
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget? _footer(BuildContext context, AppLocalizations l10n) {
    final d = document;
    void close(DocumentsDetailAction action) =>
        Navigator.of(context).pop(action);
    final buttons = [
      // Une partie (une branche, quelques élèves) se refait où elle est née.
      if (d.partial != null && !d.canOpen)
        ResultsBoardButton(
          icon: Icons.arrow_forward_rounded,
          label: l10n.docOpenOrigin,
          onPressed: () => close(DocumentsDetailAction.origin),
        ),
      if (d.canRegenerate)
        ResultsBoardButton(
          icon: Icons.replay_rounded,
          label: l10n.docRegenerate,
          primary: !d.canOpen,
          onPressed: () => close(DocumentsDetailAction.regenerate),
        ),
      if (d.canOpen)
        ResultsBoardButton(
          icon: Icons.visibility_outlined,
          label: l10n.docSee(d.pages),
          primary: true,
          onPressed: () => close(DocumentsDetailAction.open),
        ),
    ];
    if (buttons.isEmpty) return null;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: buttons,
    );
  }
}
