import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pièce jointe : vignette (image lue sur l'appareil) ou « PDF », nom,
/// taille et date d'ajout, état d'envoi, « Retirer ».
class AttachmentTile extends StatelessWidget {
  final StudentDocument document;
  final VoidCallback? onRemove;

  /// Pièce d'une année passée, déjà au serveur : « Déjà au dossier ».
  final bool alreadyOnFile;

  const AttachmentTile({
    super.key,
    required this.document,
    this.onRemove,
    this.alreadyOnFile = false,
  });

  static const double _thumb = 48;

  static String sizeLabel(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
    }
    return '${(bytes / 1024).ceil()} Ko';
  }

  /// Le refus du serveur, dit au guichet.
  static String refusalText(AppLocalizations l10n, StudentDocument document) =>
      switch (document.refusalCode) {
        'UNSUPPORTED_DOCUMENT_FORMAT' => l10n.attachmentsRefusedFormat,
        'STUDENT_DOCUMENTS_QUOTA_EXCEEDED' =>
          document.kind == StudentDocumentKind.reportCard
              ? l10n.attachmentsRefusedLevelQuota
              : l10n.attachmentsRefusedQuota,
        'REPORT_CARDS_PER_LEVEL_EXCEEDED' => l10n.attachmentsRefusedPerLevel,
        'SCHOOL_LEVEL_REQUIRED' ||
        'SCHOOL_LEVEL_NOT_ALLOWED' ||
        'UNKNOWN_SCHOOL_LEVEL' => l10n.attachmentsRefusedLevel,
        _ => l10n.attachmentsRefusedOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final meta = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumbnail(document: document, size: _thumb),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.fileName ?? document.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  l10n.attachmentsAddedOn(
                    sizeLabel(document.sizeBytes),
                    formatLocalDay(document.capturedAt.toLocal()),
                  ),
                  style: meta,
                ),
                if (alreadyOnFile)
                  Text(
                    l10n.attachmentsAlreadyOnFile,
                    style: meta.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (document.state == StudentDocumentState.pending)
                  Text(
                    l10n.attachmentsPending,
                    style: meta.copyWith(color: AppColors.warningInk),
                  ),
                if (document.state == StudentDocumentState.refused)
                  Text(
                    refusalText(l10n, document),
                    style: meta.copyWith(color: AppColors.error),
                  ),
              ],
            ),
          ),
          if (onRemove != null)
            TextButton.icon(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.attachmentsRemove),
            ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatefulWidget {
  final StudentDocument document;
  final double size;

  const _Thumbnail({required this.document, required this.size});

  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    if (!widget.document.isPdf) _read();
  }

  Future<void> _read() async {
    if (!getIt.isRegistered<ReadStudentDocumentBytesUseCase>()) return;
    final bytes = await getIt<ReadStudentDocumentBytesUseCase>()(
      widget.document.id,
    );
    if (!mounted || bytes == null) return;
    setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bytes = _bytes;
    return ClipRRect(
      borderRadius: AppRadius.brMd,
      child: Container(
        width: widget.size,
        height: widget.size,
        color: AppColors.surfaceAlt,
        alignment: Alignment.center,
        child: bytes != null
            ? Image.memory(
                bytes,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.cover,
              )
            : widget.document.isPdf
            ? Text(
                l10n.attachmentsPdf,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              )
            : const Icon(Icons.image_outlined, color: AppColors.textSecondary),
      ),
    );
  }
}
