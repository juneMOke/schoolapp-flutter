import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_bar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les pages d'un PDF posées sur le bureau du lecteur, sous sa barre de zoom.
/// À 100 %, une page tient toujours dans la largeur.
class ReaderPdfDesk extends StatefulWidget {
  /// Ce que dit la barre à gauche du zoom.
  final Widget lead;
  final PrintableDocument document;

  /// Le repli quand les pages ne se dessinent pas ; absent, celui du socle.
  final WidgetBuilder? errorBuilder;

  /// Couture de test : les pages passent par un canal de plateforme.
  final Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder;

  const ReaderPdfDesk({
    super.key,
    required this.lead,
    required this.document,
    this.errorBuilder,
    this.previewBuilder,
  });

  @override
  State<ReaderPdfDesk> createState() => _ReaderPdfDeskState();
}

class _ReaderPdfDeskState extends State<ReaderPdfDesk> {
  int _zoom = ReaderZoom.fit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ReaderBar(
        lead: widget.lead,
        zoom: _zoom,
        onZoom: (v) => setState(() => _zoom = ReaderZoom.clamp(v)),
      ),
      const Divider(height: 1, color: AppColors.finReceiptBorder),
      Expanded(
        child: CustomPaint(
          painter: const ReaderDeskPainter(),
          child: LayoutBuilder(builder: _pages),
        ),
      ),
    ],
  );

  Widget _pages(BuildContext context, BoxConstraints box) {
    const inset = AppDimensions.finReceiptInset;
    final fit = math.min(
      AppDimensions.documentViewerMaxWidth,
      box.maxWidth - 2 * inset,
    );
    final page = fit * _zoom / ReaderZoom.fit;
    final preview = widget.previewBuilder;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: math.max(box.maxWidth, page + 2 * inset),
        height: box.maxHeight,
        child: preview != null
            ? preview(context, widget.document)
            : EteeloPdfPreview(
                bytes: widget.document.bytes,
                fileName: widget.document.fileName,
                errorBuilder: widget.errorBuilder,
                deskPageWidth: page,
              ),
      ),
    );
  }
}
