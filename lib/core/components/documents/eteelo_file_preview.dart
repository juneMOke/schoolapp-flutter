import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Montre un fichier gardé sur la tablette : un PDF dans la visionneuse
/// partagée, une image en plein écran, zoomable. Rend `false` — sans rien
/// ouvrir — pour un type qui ne se prévisualise pas (un document Word).
///
/// Ni partage ni impression : une pièce ne quitte pas la tablette par ce
/// geste — le spouleur offre « Enregistrer en PDF ».
///
/// [eyebrow] et [status] (rien par défaut) : à qui est la pièce, et où elle en
/// est.
Future<bool> showEteeloFilePreview(
  BuildContext context, {
  required String title,
  required Uint8List bytes,
  required String mimeType,
  required String fileName,
  String? eyebrow,
  Widget? status,
}) async {
  if (mimeType == 'application/pdf') {
    await showEteeloDocumentViewer(
      context,
      title: title,
      eyebrow: eyebrow,
      status: status,
      document: PrintableDocument(bytes: bytes, fileName: fileName),
      canShare: false,
      canPrint: false,
    );
    return true;
  }
  if (mimeType.startsWith('image/')) {
    await showDialog<void>(
      context: context,
      builder: (_) => EteeloImageViewer(
        title: title,
        bytes: bytes,
        eyebrow: eyebrow,
        status: status,
      ),
    );
    return true;
  }
  return false;
}

/// Une image plein écran, zoomable.
class EteeloImageViewer extends StatelessWidget {
  final String title;
  final Uint8List bytes;

  /// Un surtitre, et une pastille d'état sous l'image ; `null` : rien.
  final String? eyebrow;
  final Widget? status;

  const EteeloImageViewer({
    super.key,
    required this.title,
    required this.bytes,
    this.eyebrow,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog.fullscreen(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow case final over?)
                        Text(
                          over.toUpperCase(),
                          style: AppTypography.eyebrow.copyWith(
                            color: AppColors.terreCuite,
                          ),
                        ),
                      Text(
                        title,
                        style: AppTypography.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.documentViewerCloseLabel,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  semanticLabel: title,
                ),
              ),
            ),
          ),
          if (status case final pill?)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: pill,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
