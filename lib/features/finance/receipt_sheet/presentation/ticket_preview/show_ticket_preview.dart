import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_window.dart';

/// L'aperçu d'un ticket (maquette Encaissement §21), à passer en
/// `openPreview` au flux d'impression : il montre le vrai ticket, et son pied
/// imprime, partage ou enregistre ce qu'il montre.
Future<void> showTicketPreview(
  BuildContext context,
  TicketPreviewRequest request,
) => showReaderWindow(context, (_) => TicketPreviewWindow(request: request));
