import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_bar.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_footer.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_header.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_pdf_desk.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_window.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un export PDF | Excel dans le lecteur commun des Finances : la fenêtre du
/// ticket de paiement, la bascule de format à gauche du zoom.
///
/// Ne charge rien : `CashReportViewer` garde les fichiers et leurs refus.
class CashReportReader extends StatefulWidget {
  final String title;
  final String subtitle;
  final CashReportFormat format;
  final CashReportFile? file;

  /// La bascule PDF | Excel.
  final Widget lead;

  /// Ce que montre l'écran hors d'une page PDF : attente, refus, feuille.
  final Widget body;
  final Widget Function(CashReportFile file)? pdfPreviewBuilder;

  /// Une mise en garde au-dessus du document ; aucune par défaut.
  final Widget? notice;

  const CashReportReader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.format,
    required this.file,
    required this.lead,
    required this.body,
    this.pdfPreviewBuilder,
    this.notice,
  });

  @override
  State<CashReportReader> createState() => _CashReportReaderState();
}

class _CashReportReaderState extends State<CashReportReader> {
  bool _busy = false;

  /// Un seul geste en vol : deux appuis sortiraient deux papiers.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print(CashReportFile file) {
    final failed = AppLocalizations.of(context)!.documentViewerActionFailed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    return _run(() async {
      try {
        await Printing.layoutPdf(
          onLayout: (_) => file.bytes,
          name: file.fileName,
        );
      } catch (_) {
        messenger?.showSnackBar(SnackBar(content: Text(failed)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final file = widget.file;
    final pdf = widget.format == CashReportFormat.pdf;
    final ready = file != null && !_busy;
    void close() => Navigator.of(context).maybePop();
    final print = pdf && ready ? () => _print(file) : null;
    final preview = widget.pdfPreviewBuilder;
    final notice = widget.notice;
    final body = pdf && file != null
        ? ReaderPdfDesk(
            lead: widget.lead,
            document: PrintableDocument(
              bytes: file.bytes,
              fileName: file.fileName,
            ),
            previewBuilder: preview == null ? null : (_, _) => preview(file),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReaderBar(lead: widget.lead),
              const Divider(height: 1, color: AppColors.finReceiptBorder),
              Expanded(child: widget.body),
            ],
          );
    return ReaderWindow(
      onPrint: print,
      header: ReaderHeader(
        title: widget.title,
        subtitle: widget.subtitle,
        onClose: close,
      ),
      body: notice == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                notice,
                Expanded(child: body),
              ],
            ),
      footer: ReaderFooter(
        fileName: file?.fileName ?? '',
        // La feuille Excel s'enregistre ; seul le PDF s'imprime.
        saveOnlyLabel: pdf ? null : l10n.treasuryViewerSaveSheet,
        onFile: ready
            ? (Future<void> Function(Uint8List) action) =>
                  _run(() => action(file.bytes))
            : null,
        onPrint: print,
        onClose: close,
      ),
    );
  }
}
