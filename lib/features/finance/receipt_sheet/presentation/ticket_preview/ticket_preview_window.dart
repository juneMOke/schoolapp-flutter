import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_footer.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_controller.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_desk.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_header.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_options.dart';

/// La fenêtre d'un ticket : le papier à gauche, ses réglages à droite. Sur
/// téléphone, plein écran, les réglages en feuille.
class TicketPreviewWindow extends StatefulWidget {
  final TicketPreviewRequest request;

  const TicketPreviewWindow({super.key, required this.request});

  @override
  State<TicketPreviewWindow> createState() => _TicketPreviewWindowState();
}

class _TicketPreviewWindowState extends State<TicketPreviewWindow> {
  late final _controller = TicketPreviewController(widget.request);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  Future<void> _print() async {
    if (_controller.isBusy) return;
    // Pris avant l'envoi : une thermique peut répondre trente secondes plus
    // tard, la fenêtre déjà refermée.
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    await _controller.print();
    // Le papier est sorti, ou la cause est dite : l'aperçu n'a plus d'objet.
    if (mounted && (route?.isCurrent ?? false)) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => ReaderWindow(
      onPrint: _print,
      header: TicketPreviewHeader(request: widget.request, onClose: _close),
      body: TicketPreviewDesk(
        controller: _controller,
        onOptions: ReaderWindow.isNarrow(context)
            ? () => showTicketPreviewOptions(context, _controller)
            : null,
      ),
      side: TicketPreviewOptions(controller: _controller),
      footer: ReaderFooter(
        fileName: _controller.fileName,
        // Le PDF partagé ou enregistré est celui qui est montré (format et
        // contenu choisis).
        onFile: _controller.isBusy ? null : _controller.withPdf,
        onPrint: _controller.isBusy ? null : _print,
        printing: _controller.busy == TicketPreviewBusy.printing,
        onClose: _close,
      ),
    ),
  );
}
