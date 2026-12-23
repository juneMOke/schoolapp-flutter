import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_window.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_modal_host.dart';

/// L'aperçu du ticket d'un paiement (maquette Encaissement §21), à passer en
/// `openPreview` au flux d'impression : il montre le vrai ticket, et son pied
/// imprime, partage ou enregistre ce qu'il montre.
Future<void> showTicketPreview(
  BuildContext context,
  TicketPreviewRequest request,
) {
  FocusManager.instance.primaryFocus?.unfocus();
  return etShowPopin<void>(
    context,
    (_) => TightTextTheme(
      child: ReceiptModalHost(child: TicketPreviewWindow(request: request)),
    ),
    blurred: true,
    overShell: true,
  );
}
