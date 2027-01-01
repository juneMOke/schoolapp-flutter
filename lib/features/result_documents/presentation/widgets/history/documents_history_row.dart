import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/history/documents_value_pill.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une génération : le document et son périmètre, sa taille, quand et par
/// qui, ce qu'il vaut, et l'œil qui ouvre son détail.
class DocumentsHistoryRow extends StatelessWidget {
  final ResultDocument document;

  /// En colonnes, ou empilée au téléphone.
  final bool table;

  /// La ligne qui vient d'arriver flashe en or.
  final bool flash;

  /// Son PDF arrive : l'œil laisse place à l'attente.
  final bool opening;
  final VoidCallback onOpen;

  const DocumentsHistoryRow({
    super.key,
    required this.document,
    required this.table,
    required this.flash,
    this.opening = false,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = document;
    final title = DocumentsLook.title(l10n, d);
    final day = d.generatedAt == null
        ? '—'
        : ResultsFormat.longDay(context, d.generatedAt!);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMuted,
      fontWeight: FontWeight.w400,
      height: 1.3,
      letterSpacing: 0,
    );
    final body = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textSecondary,
      height: 1.3,
    );
    final head = Text(
      title,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0,
      ),
    );
    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: table ? AppSpacing.lg : AppSpacing.md,
        vertical: AppDimensions.docCellGap,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.docRowIcon,
            height: AppDimensions.docRowIcon,
            decoration: BoxDecoration(
              color: DocumentsLook.soft(d.choice.kind),
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(
              DocumentsLook.icon(d.choice.kind),
              size: AppDimensions.rdTabIcon,
              color: DocumentsLook.ink(d.choice.kind),
            ),
          ),
          SizedBox(width: table ? AppSpacing.sectionGap : AppSpacing.md - 2),
          if (table) ...[
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  head,
                  Text(d.scopeLabel, style: muted),
                ],
              ),
            ),
            Expanded(flex: 3, child: Text(_size(l10n), style: body)),
            SizedBox(
              width: AppDimensions.docRowDate,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day, style: body),
                  Text(
                    d.mine ? l10n.docYou : d.generatedBy ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            SizedBox(
              width: AppDimensions.docRowPill,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DocumentsValuePill(document: d),
              ),
            ),
          ] else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  head,
                  Text('${d.scopeLabel} · $day', style: muted),
                  const SizedBox(height: AppSpacing.xs - 1),
                  DocumentsValuePill(document: d, showIcon: false),
                ],
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
          _eye(context, l10n, '$title, ${d.scopeLabel}'),
        ],
      ),
    );
    return DocumentsRowFlash(
      active: flash,
      child: InkWell(
        onTap: onOpen,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.docRowHeight - 1,
          ),
          child: row,
        ),
      ),
    );
  }

  String _size(AppLocalizations l10n) => document.isSpreadsheet
      ? l10n.docRowSheet(document.classes)
      : l10n.docRowSize(document.classes, document.pages);

  Widget _eye(BuildContext context, AppLocalizations l10n, String name) {
    final side = pointerTarget(context, AppDimensions.docRowEye);
    return IconButton(
      tooltip: l10n.docOpenDetail(name),
      onPressed: onOpen,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Container(
        width: AppDimensions.docRowEye,
        height: AppDimensions.docRowEye,
        decoration: BoxDecoration(
          color: AppColors.rdEye,
          borderRadius: BorderRadius.circular(AppDimensions.rdMedallionRadius),
        ),
        child: opening
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.bleuArdoise,
                ),
              )
            : const Icon(
                Icons.visibility_outlined,
                size: AppDimensions.rdMedallionIcon,
                color: AppColors.bleuArdoise,
              ),
      ),
    );
  }
}

/// L'éclat or d'une ligne neuve (M4).
class DocumentsRowFlash extends StatelessWidget {
  final bool active;
  final Widget child;

  const DocumentsRowFlash({
    super.key,
    required this.active,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    if (!resultsMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: AppMotion.docRowFlash,
      child: child,
      builder: (context, t, child) => ColoredBox(
        color: AppColors.orDoux.withValues(alpha: 0.35 * t),
        child: child,
      ),
    );
  }
}
