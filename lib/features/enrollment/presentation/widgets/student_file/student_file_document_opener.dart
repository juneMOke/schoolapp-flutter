import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/attachments/attachment_document.dart';
import 'package:school_app_flutter/core/attachments/attachment_ref.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre une pièce jointe du dossier dans la visionneuse partagée (I9) :
/// les octets du magasin chiffré de l'appareil, une image ou un PDF.
/// Une pièce encore au serveur le dit, sans rien télécharger d'ici.
Future<void> openStudentDocument(
  BuildContext context,
  StudentDocument document, {
  required String title,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (!getIt.isRegistered<ReadStudentDocumentBytesUseCase>()) return;
  final bytes = await getIt<ReadStudentDocumentBytesUseCase>()(document.id);
  if (!context.mounted) return;
  if (bytes == null) {
    AppSnackBar.showError(context, l10n.studentFileAttachmentUnavailable);
    return;
  }
  final name = document.fileName?.trim().isNotEmpty ?? false
      ? document.fileName!
      : title;
  final printable = await AttachmentDocument.compose([
    (
      ref: AttachmentRef(
        name: name,
        mimeType: document.mimeType,
        sizeBytes: document.sizeBytes,
        sha256: '',
      ),
      bytes: bytes,
    ),
  ], fileName: name);
  if (!context.mounted) return;
  if (printable == null) {
    AppSnackBar.showError(context, l10n.studentFileAttachmentNotViewable);
    return;
  }
  // Une pièce d'identité d'un mineur : on la lit, on l'imprime au besoin,
  // on ne la partage pas d'ici.
  await showEteeloDocumentViewer(
    context,
    title: title,
    document: printable,
    canShare: false,
  );
}
