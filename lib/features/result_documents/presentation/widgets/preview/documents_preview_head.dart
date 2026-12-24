import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La tête sombre de l'aperçu, teintée de la couleur du document.
class DocumentsPreviewHead extends StatelessWidget {
  final ResultDocumentKind kind;
  final String subtitle;
  final ResultDocumentPreview? preview;
  final GlobalKey iconKey;

  const DocumentsPreviewHead({
    super.key,
    required this.kind,
    required this.subtitle,
    required this.preview,
    required this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preview;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.kubaBannerStart,
            AppColors.kubaBannerMid,
            AppColors.kubaBannerEnd,
          ],
        ),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          if (kind != ResultDocumentKind.bulletins)
            Positioned.fill(
              child: ResultsHeadTint(color: DocumentsLook.ink(kind)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.rdTabPad,
              AppDimensions.rdTabPad,
              AppDimensions.rdTabPad,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.docPreview,
                  style: AppTypography.rdCardNote.copyWith(
                    color: AppColors.orDoux,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      key: iconKey,
                      DocumentsLook.icon(kind),
                      size: AppDimensions.docKindCheck,
                      color: AppColors.orDoux,
                    ),
                    const SizedBox(width: AppDimensions.docCellGap),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          DocumentsLook.label(l10n, kind),
                          style: AppTypography.resultsBannerTitleCompact
                              .copyWith(
                                color: AppColors.kubaBannerOn,
                                letterSpacing: 0,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  subtitle,
                  style: AppTypography.resultsBannerText.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: [
                      _figure(p?.classes, l10n.docUnitClasses),
                      _figure(p?.students, l10n.docUnitStudents),
                      _figure(p?.pages, l10n.docUnitPages),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _figure(int? value, String Function(int) unit) => Expanded(
    child: MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.docPreviewTile,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.docCellGap,
          vertical: AppSpacing.tight,
        ),
        decoration: BoxDecoration(
          color: AppColors.kubaBannerTile,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.calendarBannerTileBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              child: ResultsCount(
                value: value?.toDouble(),
                format: ResultsFormat.whole,
                style: AppTypography.titleLarge.copyWith(
                  fontSize: AppSpacing.sectionGap,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  letterSpacing: 0,
                  color: AppColors.kubaBannerOn,
                ),
              ),
            ),
            FittedBox(
              child: Text(
                unit(value ?? 0),
                style: AppTypography.rdMicro.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
