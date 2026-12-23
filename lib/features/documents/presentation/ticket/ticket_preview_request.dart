import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';

/// Le papier sur lequel sortir un ticket.
enum TicketPaperFormat {
  /// Le rouleau de caisse : la thermique, ou le spouleur d'un poste de bureau.
  roll,

  /// Une feuille A4 : toujours le spouleur, le ticket à découper.
  sheet,
}

/// Ce que le caissier laisse sur le papier.
typedef TicketContent = ({bool balance, bool history});

/// Tout ce qu'un écran d'aperçu propre à un module reçoit du flux
/// d'impression : le ticket déjà composé et contrôlé, et le geste qui le
/// sort (thermique, repli PDF, trace), que l'écran n'a pas à connaître.
sealed class TicketPreviewRequest {
  final TicketLogoBand? logoBand;
  final String cutNotice;
  final int initialCopies;

  const TicketPreviewRequest({
    required this.logoBand,
    required this.cutNotice,
    required this.initialCopies,
  });

  String get reference;
  String get studentName;

  /// « Original » ou « Duplicata » ; `null` quand le papier n'en dit rien.
  TicketPrintMention? get mention => null;

  /// Un bloc que ce ticket ne porte pas n'a pas d'interrupteur : il ne
  /// changerait rien au papier.
  bool get hasBalance => false;
  bool get hasHistory => false;

  /// Les lignes montrées, exactement celles qui s'impriment.
  List<TicketLine> lines(TicketContent content);

  Future<void> print({
    required TicketContent content,
    required int copies,
    required TicketPaperFormat format,
  });
}

/// Le geste « imprimer » du ticket d'un paiement : le [model] tel qu'il est
/// montré (contenu choisi), en [copies] exemplaires, sur [format].
typedef TicketPreviewPrint =
    Future<void> Function({
      required TicketReceiptModel model,
      required int copies,
      required TicketPaperFormat format,
    });

/// Le ticket d'un paiement en vigueur.
class PaymentTicketPreview extends TicketPreviewRequest {
  final TicketReceiptModel model;
  final TicketPreviewPrint onPrint;

  const PaymentTicketPreview({
    required this.model,
    required super.logoBand,
    required super.cutNotice,
    required super.initialCopies,
    required this.onPrint,
  });

  @override
  String get reference => model.reference;
  @override
  String get studentName => model.studentFullName;
  @override
  TicketPrintMention? get mention => model.printMention;
  @override
  bool get hasBalance =>
      (model.remainingBalance?.isNotEmpty ?? false) ||
      model.exigibleAfter != null;
  @override
  bool get hasHistory => model.printedPayments.isNotEmpty;

  TicketReceiptModel _with(TicketContent content) =>
      model.withContent(balance: content.balance, history: content.history);

  @override
  List<TicketLine> lines(TicketContent content) => TicketTextLayout.renderRich(
    _with(content),
    columns: PdfTicketRenderer.columns,
  );

  @override
  Future<void> print({
    required TicketContent content,
    required int copies,
    required TicketPaperFormat format,
  }) => onPrint(model: _with(content), copies: copies, format: format);
}

/// Le ticket d'annulation : un papier sans réglage de contenu.
class CancellationTicketPreview extends TicketPreviewRequest {
  @override
  final String reference;
  @override
  final String studentName;
  final List<TicketLine> ticketLines;
  final Future<void> Function({
    required int copies,
    required TicketPaperFormat format,
  })
  onPrint;

  const CancellationTicketPreview({
    required this.reference,
    required this.studentName,
    required this.ticketLines,
    required super.logoBand,
    required super.cutNotice,
    required super.initialCopies,
    required this.onPrint,
  });

  @override
  List<TicketLine> lines(TicketContent content) => ticketLines;

  @override
  Future<void> print({
    required TicketContent content,
    required int copies,
    required TicketPaperFormat format,
  }) => onPrint(copies: copies, format: format);
}

/// Ouvre l'aperçu, et rend la main à sa fermeture.
typedef TicketPreviewOpener =
    Future<void> Function(BuildContext context, TicketPreviewRequest request);
