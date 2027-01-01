import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une rubrique de pièces (R10) : icône, titre, « Aucun fichier » /
/// « n fichiers », les pièces, puis « Photographier » et « Choisir un
/// fichier ». Une rubrique à fichier unique masque ses boutons une fois
/// remplie ; un nouvel acte remplace l'ancien en le retirant d'abord.
class AttachmentSection extends StatelessWidget {
  final StudentDocumentKind kind;
  final List<StudentDocument> documents;
  final bool editable;
  final bool busy;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickFile;
  final ValueChanged<StudentDocument> onRemove;

  /// Titre propre (bulletin d'une classe) ; sinon celui du type.
  final String? title;

  /// Nombre de fichiers au plus ; `null` : 1 pour un type unique, sinon
  /// sans limite.
  final int? maxFiles;

  /// Faux : rubrique en lecture (autres bulletins) — pas d'ajout.
  final bool acceptsNew;

  /// L'année du dossier : une pièce d'une autre année, déjà au serveur, dit
  /// « Déjà au dossier ».
  final String? academicYearId;

  const AttachmentSection({
    super.key,
    required this.kind,
    required this.documents,
    required this.editable,
    required this.busy,
    required this.onTakePhoto,
    required this.onPickFile,
    required this.onRemove,
    this.title,
    this.maxFiles,
    this.acceptsNew = true,
    this.academicYearId,
  });

  bool _alreadyOnFile(StudentDocument d) =>
      d.state == StudentDocumentState.synced &&
      d.academicYearId != null &&
      d.academicYearId != academicYearId;

  static String titleOf(AppLocalizations l10n, StudentDocumentKind kind) =>
      switch (kind) {
        StudentDocumentKind.birthCertificate => l10n.attachmentsKindBirth,
        StudentDocumentKind.reportCard => l10n.attachmentsKindReports,
        StudentDocumentKind.other => l10n.attachmentsKindOther,
      };

  static IconData iconOf(StudentDocumentKind kind) => switch (kind) {
    StudentDocumentKind.birthCertificate => Icons.description_outlined,
    StudentDocumentKind.reportCard => Icons.menu_book_outlined,
    StudentDocumentKind.other => Icons.attach_file_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final max = maxFiles ?? (kind.single ? 1 : null);
    final full = max != null && documents.length >= max;
    final canAdd = editable && acceptsNew && !full;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(iconOf(kind), color: AppColors.bleuArdoise),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title ?? titleOf(l10n, kind),
                  style: AppTypography.titleSmall,
                ),
              ),
              Text(
                documents.isEmpty
                    ? l10n.attachmentsNoFile
                    : maxFiles != null
                    ? l10n.attachmentsFileCountOf(documents.length, maxFiles!)
                    : l10n.attachmentsFileCount(documents.length),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          for (final document in documents)
            AttachmentTile(
              document: document,
              alreadyOnFile: _alreadyOnFile(document),
              onRemove: editable && !busy ? () => onRemove(document) : null,
            ),
          if (canAdd) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                EteeloButton.secondary(
                  label: l10n.attachmentsTakePhoto,
                  icon: Icons.photo_camera_outlined,
                  fullWidth: false,
                  onPressed: busy ? null : onTakePhoto,
                ),
                EteeloButton.secondary(
                  label: l10n.attachmentsPickFile,
                  icon: Icons.upload_file_rounded,
                  fullWidth: false,
                  onPressed: busy ? null : onPickFile,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
