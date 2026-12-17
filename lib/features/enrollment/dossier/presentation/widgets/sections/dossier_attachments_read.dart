import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 5 en lecture (R11) : acte de naissance, bulletins, autre pièce ;
/// « non fournie » en pointillé, ou le fichier.
class DossierAttachmentsRead extends StatelessWidget {
  final DossierFacts facts;

  /// Ouvre une pièce fournie (visionneuse, lot suivant) ; `null` : lecture.
  final ValueChanged<DossierAttachment>? onOpen;

  const DossierAttachmentsRead({super.key, required this.facts, this.onOpen});

  static IconData iconOf(StudentDocumentKind kind) => switch (kind) {
    StudentDocumentKind.birthCertificate => Icons.description_outlined,
    StudentDocumentKind.reportCard => Icons.menu_book_outlined,
    StudentDocumentKind.other => Icons.attach_file_rounded,
  };

  static String titleOf(AppLocalizations l10n, StudentDocumentKind kind) =>
      switch (kind) {
        StudentDocumentKind.birthCertificate => l10n.pdAttachBirth,
        StudentDocumentKind.reportCard => l10n.pdAttachReportCards,
        StudentDocumentKind.other => l10n.pdAttachOther,
      };

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final kind in StudentDocumentKind.values)
        _Tile(kind: kind, files: facts.attachmentsOf(kind), onOpen: onOpen),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (!dossierWideCard(box.maxWidth)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                tiles[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.md),
              Expanded(child: tiles[i]),
            ],
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final StudentDocumentKind kind;
  final List<DossierAttachment> files;
  final ValueChanged<DossierAttachment>? onOpen;

  const _Tile({required this.kind, required this.files, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = DossierSection.attachments.tone;
    final provided = files.isNotEmpty;
    final refused =
        provided && files.every((f) => f.state == StudentDocumentState.refused);
    final sub = !provided
        ? l10n.pdNotProvided
        : refused
        ? l10n.pdAttachRefused
        : files.length == 1
        ? files.single.fileName
        : l10n.pdAttachFiles(files.length);
    final body = Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: provided ? PdTones.faint(tone) : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: provided ? Border.all(color: PdTones.line(tone)) : null,
      ),
      child: Row(
        children: [
          Container(
            width: PdDim.tileIcon,
            height: PdDim.tileIcon,
            decoration: BoxDecoration(
              color: provided ? tone : PdTones.soft(AppColors.gestureNeutral),
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(
              DossierAttachmentsRead.iconOf(kind),
              size: PdDim.sectionGlyph,
              color: provided ? AppColors.textOnDark : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DossierAttachmentsRead.titleOf(l10n, kind),
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: refused ? AppColors.error : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final open = onOpen;
    final tile = provided
        ? body
        : CustomPaint(
            foregroundPainter: const DashedRRectPainter(
              color: AppColors.borderStrong,
              borderRadius: AppRadius.brMd,
              dash: PdDim.dashWidth,
              gap: PdDim.dashGap,
            ),
            child: body,
          );
    if (open == null || !provided || files.length != 1) return tile;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: () => open(files.single),
        child: tile,
      ),
    );
  }
}
