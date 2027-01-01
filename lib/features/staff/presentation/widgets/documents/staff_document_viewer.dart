import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_document_row.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_file_preview.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';

/// Montre une pièce du dossier : un PDF dans la visionneuse partagée, une
/// photo en plein écran, zoomable ([showEteeloFilePreview]).
///
/// Ni partage ni impression : une pièce d'identité ou un diplôme ne quitte
/// pas la tablette par ce geste — le spouleur offre « Enregistrer en PDF ».
///
/// Le « montrée ou non » de la visionneuse est ignoré : le dossier
/// n'accepte que PDF et images (`DocumentCapturePolicy.staffDocument`), qui
/// se prévisualisent toujours.
Future<void> showStaffDocumentViewer(
  BuildContext context, {
  required String title,
  required String eyebrow,
  required RecordSyncState state,
  required StaffDocumentContent content,
}) => showEteeloFilePreview(
  context,
  title: title,
  eyebrow: eyebrow,
  status: StaffPill(child: RecordSyncPill(state: state)),
  bytes: content.bytes,
  mimeType: content.mimeType,
  fileName: content.fileName,
);
