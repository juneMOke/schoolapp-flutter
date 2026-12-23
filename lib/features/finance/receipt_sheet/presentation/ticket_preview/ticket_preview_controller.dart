import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_copies.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';

/// Le geste en cours au pied de l'aperçu.
enum TicketPreviewBusy { none, printing, file }

/// Les réglages d'un tirage : format, exemplaires, contenu, et le zoom de
/// l'aperçu. Rien n'est enregistré : ils ne valent que pour ce papier.
class TicketPreviewController extends ChangeNotifier {
  TicketPreviewController(this.request)
    : _copies = TicketCopies.clamp(request.initialCopies);

  static const int zoomMin = 50;
  static const int zoomMax = 200;
  static const int zoomStep = 25;
  static const int zoomFit = 100;

  final TicketPreviewRequest request;

  TicketPaperFormat _format = TicketPaperFormat.roll;
  int _copies;

  /// Le reste à payer et les derniers paiements, allumés tous les deux au
  /// départ (demande du 2026-12-23) : le caissier retire ce qu'il ne veut pas.
  bool _balance = true;
  bool _history = true;
  int _zoom = zoomFit;
  TicketPreviewBusy _busy = TicketPreviewBusy.none;
  bool _disposed = false;

  TicketPaperFormat get format => _format;
  int get copies => _copies;
  bool get balance => _balance;
  bool get history => _history;
  int get zoom => _zoom;
  TicketPreviewBusy get busy => _busy;
  bool get isBusy => _busy != TicketPreviewBusy.none;

  /// Un bloc que ce ticket ne porte pas n'a pas d'interrupteur : il ne
  /// changerait rien au papier.
  bool get hasBalance =>
      (request.model.remainingBalance?.isNotEmpty ?? false) ||
      request.model.exigibleAfter != null;
  bool get hasHistory => request.model.printedPayments.isNotEmpty;

  /// Le ticket montré, et exactement celui qui s'imprime.
  TicketReceiptModel get model =>
      request.model.withContent(balance: _balance, history: _history);

  List<TicketLine> get lines =>
      TicketTextLayout.renderRich(model, columns: PdfTicketRenderer.columns);

  set format(TicketPaperFormat value) => _set(() {
    _format = value;
    _zoom = zoomFit;
  });
  set copies(int value) => _set(() => _copies = TicketCopies.clamp(value));
  set balance(bool value) => _set(() => _balance = value);
  set history(bool value) => _set(() => _history = value);
  set zoom(int value) => _set(() => _zoom = value.clamp(zoomMin, zoomMax));

  /// Le PDF de ce qui est montré, dans le format choisi.
  Future<Uint8List> pdf() => PdfTicketRenderer.render(
    model,
    format: _format == TicketPaperFormat.sheet
        ? PdfPageFormat.a4
        : PdfTicketRenderer.pageFormat,
    cutNotice: request.cutNotice,
    logoBand: request.logoBand,
  );

  String get fileName => '${request.model.reference}.pdf';

  Future<void> print() => _during(
    TicketPreviewBusy.printing,
    () => request.print(model: model, copies: _copies, format: _format),
  );

  Future<void> withPdf(Future<void> Function(Uint8List bytes) action) =>
      _during(TicketPreviewBusy.file, () async => action(await pdf()));

  /// Un seul geste en vol : deux appuis sortiraient deux papiers.
  Future<void> _during(
    TicketPreviewBusy kind,
    Future<void> Function() action,
  ) async {
    if (isBusy) return;
    _set(() => _busy = kind);
    try {
      await action();
    } finally {
      _set(() => _busy = TicketPreviewBusy.none);
    }
  }

  void _set(VoidCallback change) {
    if (_disposed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
