import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_bar.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_footer.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_header.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_pdf_desk.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre un PDF déjà produit dans le lecteur des Finances : la même fenêtre
/// que l'aperçu d'un ticket de paiement (demande du 2026-12-23).
///
/// Les autres modules gardent `showEteeloDocumentViewer`.
Future<void> showDocumentReader(
  BuildContext context, {
  required String title,
  required PrintableDocument document,
  String? subtitle,
  Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder,
  Widget? printOptions,
  Future<void> Function()? onPrint,
}) => showReaderWindow(
  context,
  (_) => DocumentReader(
    title: title,
    subtitle: subtitle ?? document.reference,
    document: document,
    previewBuilder: previewBuilder,
    printOptions: printOptions,
    onPrint: onPrint,
  ),
);

/// La fenêtre de lecture d'un PDF. Tant que [document] est nul, [placeholder]
/// (chargement, erreur) tient sa place et les gestes du pied sont éteints.
class DocumentReader extends StatefulWidget {
  final String title;
  final String? subtitle;
  final PrintableDocument? document;
  final Widget? placeholder;

  /// À gauche du zoom ; absent, « Document PDF ».
  final Widget? lead;
  final WidgetBuilder? errorBuilder;
  final Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder;

  /// Un réglage d'impression (nombre d'exemplaires) : à droite du papier, au
  /// pied sur téléphone.
  final Widget? printOptions;

  /// Un « Imprimer » propre à l'appelant (thermique, lot) ; le lecteur se
  /// ferme ensuite, le papier est sorti ou la cause est dite. Absent, le
  /// spouleur du système.
  final Future<void> Function()? onPrint;

  const DocumentReader({
    super.key,
    required this.title,
    required this.document,
    this.subtitle,
    this.placeholder,
    this.lead,
    this.errorBuilder,
    this.previewBuilder,
    this.printOptions,
    this.onPrint,
  });

  @override
  State<DocumentReader> createState() => _DocumentReaderState();
}

class _DocumentReaderState extends State<DocumentReader> {
  bool _printing = false;
  bool _filing = false;

  void _close() => Navigator.of(context).maybePop();

  /// Un seul geste en vol : deux appuis sortiraient deux papiers.
  bool get _busy => _printing || _filing;

  Future<void> _print(PrintableDocument document) async {
    if (_busy) return;
    if (widget.onPrint case final custom?) return _printWith(custom);
    final failed = AppLocalizations.of(context)!.documentViewerActionFailed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _printing = true);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => document.bytes,
        name: document.fileName,
      );
    } catch (_) {
      // Le document est intact et toujours à l'écran : seul le geste a échoué.
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _printWith(Future<void> Function() print) async {
    // Pris avant l'envoi : une thermique peut répondre trente secondes plus
    // tard, le lecteur déjà refermé.
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    setState(() => _printing = true);
    try {
      await print();
    } finally {
      if (mounted) setState(() => _printing = false);
    }
    if (mounted && (route?.isCurrent ?? false)) navigator.pop();
  }

  Future<void> _withFile(
    PrintableDocument document,
    Future<void> Function(Uint8List bytes) action,
  ) async {
    if (_busy) return;
    setState(() => _filing = true);
    try {
      await action(document.bytes);
    } finally {
      if (mounted) setState(() => _filing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final document = widget.document;
    final lead =
        widget.lead ?? Text(l10n.finReaderDocument, style: ReaderBar.label);
    final ready = document != null && !_busy;
    final options = widget.printOptions;
    final narrow = ReaderWindow.isNarrow(context);
    final footer = ReaderFooter(
      fileName: document?.fileName ?? '',
      onFile: ready ? (action) => _withFile(document, action) : null,
      onPrint: ready ? () => _print(document) : null,
      printing: _printing,
      onClose: _close,
    );
    return ReaderWindow(
      onPrint: ready ? () => _print(document) : null,
      header: ReaderHeader(
        title: widget.title,
        subtitle: widget.subtitle,
        onClose: _close,
      ),
      body: document == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReaderBar(lead: lead),
                const Divider(height: 1, color: AppColors.finReceiptBorder),
                Expanded(child: widget.placeholder ?? const SizedBox.shrink()),
              ],
            )
          : ReaderPdfDesk(
              lead: lead,
              document: document,
              errorBuilder: widget.errorBuilder,
              previewBuilder: widget.previewBuilder,
            ),
      side: options == null
          ? null
          : Padding(
              padding: const EdgeInsets.all(AppDimensions.finReceiptInset),
              child: options,
            ),
      footer: options == null || !narrow
          ? footer
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.finReceiptInset,
                  ),
                  child: options,
                ),
                footer,
              ],
            ),
    );
  }
}
