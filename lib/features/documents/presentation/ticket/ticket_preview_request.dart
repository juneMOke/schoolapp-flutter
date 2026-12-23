import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';

/// Le papier sur lequel sortir un ticket.
enum TicketPaperFormat {
  /// Le rouleau de caisse : la thermique, ou le spouleur d'un poste de bureau.
  roll,

  /// Une feuille A4 : toujours le spouleur, le ticket à découper.
  sheet,
}

/// Le geste « imprimer » d'un aperçu : le [model] tel qu'il est montré
/// (contenu choisi), en [copies] exemplaires, sur [format].
typedef TicketPreviewPrint =
    Future<void> Function({
      required TicketReceiptModel model,
      required int copies,
      required TicketPaperFormat format,
    });

/// Tout ce qu'un écran d'aperçu propre à un module reçoit du flux
/// d'impression : le ticket déjà composé et contrôlé, et le geste qui le
/// sort (thermique, repli PDF, trace), que l'écran n'a pas à connaître.
class TicketPreviewRequest {
  final TicketReceiptModel model;
  final TicketLogoBand? logoBand;
  final String cutNotice;
  final int initialCopies;
  final TicketPreviewPrint print;

  const TicketPreviewRequest({
    required this.model,
    required this.logoBand,
    required this.cutNotice,
    required this.initialCopies,
    required this.print,
  });
}

/// Ouvre l'aperçu, et rend la main à sa fermeture.
typedef TicketPreviewOpener =
    Future<void> Function(BuildContext context, TicketPreviewRequest request);
