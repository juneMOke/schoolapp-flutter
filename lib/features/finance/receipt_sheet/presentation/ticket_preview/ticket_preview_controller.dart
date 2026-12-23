import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_bar.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_copies.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';

/// Le geste en cours au pied de l'aperçu.
enum TicketPreviewBusy { none, printing, file }

/// Les réglages d'un tirage : format, exemplaires, contenu, et le zoom de
/// l'aperçu. Rien n'est enregistré : ils ne valent que pour ce papier.
class TicketPreviewController extends ChangeNotifier {
  TicketPreviewController(this.request)
    : _copies = TicketCopies.clamp(request.initialCopies);

  final TicketPreviewRequest request;

  TicketPaperFormat _format = TicketPaperFormat.roll;
  int _copies;

  /// Le reste à payer et les derniers paiements, allumés tous les deux au
  /// départ (demande du 2026-12-23) : le caissier retire ce qu'il ne veut pas.
  bool _balance = true;
  bool _history = true;
  int _zoom = ReaderZoom.fit;
  TicketPreviewBusy _busy = TicketPreviewBusy.none;
  bool _disposed = false;

  TicketPaperFormat get format => _format;
  int get copies => _copies;
  bool get balance => _balance;
  bool get history => _history;
  int get zoom => _zoom;
  TicketPreviewBusy get busy => _busy;
  bool get isBusy => _busy != TicketPreviewBusy.none;

  bool get hasBalance => request.hasBalance;
  bool get hasHistory => request.hasHistory;

  TicketContent get _content => (balance: _balance, history: _history);

  /// Le ticket montré, et exactement celui qui s'imprime.
  List<TicketLine> get lines => request.lines(_content);

  set format(TicketPaperFormat value) => _set(() {
    _format = value;
    _zoom = ReaderZoom.fit;
  });
  set copies(int value) => _set(() => _copies = TicketCopies.clamp(value));
  set balance(bool value) => _set(() => _balance = value);
  set history(bool value) => _set(() => _history = value);
  set zoom(int value) => _set(() => _zoom = ReaderZoom.clamp(value));

  /// Le PDF de ce qui est montré, dans le format choisi.
  Future<Uint8List> pdf() => PdfTicketRenderer.renderRichLines(
    lines,
    format: _format == TicketPaperFormat.sheet
        ? PdfPageFormat.a4
        : PdfTicketRenderer.pageFormat,
    cutNotice: request.cutNotice,
    logoBand: request.logoBand,
  );

  String get fileName => '${request.reference}.pdf';

  Future<void> print() => _during(
    TicketPreviewBusy.printing,
    () => request.print(content: _content, copies: _copies, format: _format),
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
