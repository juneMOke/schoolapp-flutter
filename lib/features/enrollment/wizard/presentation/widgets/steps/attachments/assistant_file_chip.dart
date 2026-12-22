import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un fichier ajouté : « acte-naissance.jpg · 56 Ko ✕ ». Une pastille basse
/// dont la croix garde une cible de 48. Dessous, s'il y a lieu : déjà au
/// dossier, en attente d'envoi ou refusé.
class AssistantFileChip extends StatelessWidget {
  final StudentDocument document;
  final bool alreadyOnFile;

  /// Dans l'assistant rien n'est encore parti : le dire n'apprend rien.
  final bool showPending;
  final VoidCallback? onRemove;

  const AssistantFileChip({
    super.key,
    required this.document,
    required this.alreadyOnFile,
    required this.showPending,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refused = document.state == StudentDocumentState.refused;
    final base = AppTypography.bodySmall;
    final (String, Color)? mention = refused
        ? (AttachmentTile.refusalText(l10n, document), AppColors.error)
        : alreadyOnFile
        ? (l10n.attachmentsAlreadyOnFile, AppColors.success)
        : showPending && document.state == StudentDocumentState.pending
        ? (l10n.attachmentsPending, AppColors.warningInk)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Positioned.fill(
              top: AppDimensions.asstDocChipInset,
              bottom: AppDimensions.asstDocChipInset,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: refused
                      ? AppColors.gestureDangerSoft
                      : AppColors.asstDocChipFill,
                  borderRadius: AppRadius.brMd,
                  border: Border.all(
                    color: refused
                        ? AppColors.error
                        : AppColors.asstDocChipBorder,
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTouchTarget,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: AppSpacing.md),
                  Icon(
                    document.isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                    size: AppDimensions.asstStepGlyphCompact,
                    color: AppColors.bleuArdoise,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimensions.asstDocChipNameMax,
                      ),
                      child: Text(
                        document.fileName ?? document.id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: base.copyWith(
                          color: AppColors.bleuProfond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    ' · ${AttachmentTile.sizeLabel(document.sizeBytes)}',
                    style: base.copyWith(color: AppColors.textSecondary),
                  ),
                  if (onRemove == null)
                    const SizedBox(width: AppSpacing.md)
                  else
                    IconButton(
                      onPressed: onRemove,
                      tooltip: l10n.attachmentsRemove,
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTouchTarget,
                        minHeight: AppDimensions.minTouchTarget,
                      ),
                      iconSize: AppDimensions.asstStepGlyphCompact,
                      color: AppColors.textSecondary,
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (mention != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(mention.$1, style: base.copyWith(color: mention.$2)),
          ),
      ],
    );
  }
}
