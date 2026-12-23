import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_block_geometry.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_qr_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_band_painter.dart';

/// Le ticket à l'écran, dessiné depuis les **mêmes lignes** que la thermique
/// et le PDF ([TicketTextLayout.renderRich]) : net à tous les zooms. C'est un
/// fac-similé, la taille du texte du téléphone ne le reflue pas.
class TicketPaper extends StatelessWidget {
  final List<TicketLine> lines;
  final TicketLogoBand? logoBand;
  final double width;

  const TicketPaper({
    super.key,
    required this.lines,
    required this.logoBand,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    // Les proportions du bloc imprimé : 80 mm, 5 mm de marge de chaque côté.
    final padding =
        width *
        TicketBlockGeometry.blockPadding /
        TicketBlockGeometry.blockWidth;
    final textWidth = width - 2 * padding;
    final size = TicketBlockGeometry.fontSizeFor(textWidth);
    final style = AppTextStyles.identifier.copyWith(
      fontSize: size,
      letterSpacing: 0,
      color: AppColors.finReceiptPaperInk,
    );
    final band = logoBand;
    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (band != null && band.isUsable)
            TicketBandImage(band: band, width: textWidth),
          for (final line in lines) _line(line, style, textWidth),
        ],
      ),
    );
  }

  static Widget _line(TicketLine line, TextStyle style, double width) {
    if (line.qrPayload case final payload?) {
      final band = TicketQrBand.of(
        payload,
        paperDots: TicketQrBand.paperDotsFor(TicketTextLayout.defaultColumns),
      );
      if (band != null && band.isUsable) {
        return TicketBandImage(band: band, width: width);
      }
    }
    if (line.text.isEmpty) return SizedBox(height: style.fontSize);
    return Text.rich(
      TextSpan(
        children: [
          for (final run in line.runs)
            TextSpan(
              text: run.text,
              style: run.bold
                  ? const TextStyle(fontWeight: FontWeight.w700)
                  : null,
            ),
        ],
      ),
      style: style,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      textScaler: TextScaler.noScaling,
    );
  }
}

/// La page A4 du même ticket : le bloc à découper en haut à gauche, comme le
/// PDF de bureau, avec ses traits de coupe et la consigne.
class TicketSheetPaper extends StatelessWidget {
  final List<TicketLine> lines;
  final TicketLogoBand? logoBand;
  final String cutNotice;
  final double width;

  const TicketSheetPaper({
    super.key,
    required this.lines,
    required this.logoBand,
    required this.cutNotice,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    const format = PdfPageFormat.a4;
    final scale = width / format.width;
    final margins = TicketBlockGeometry.sheetMarginsFor(format);
    final block = TicketBlockGeometry.blockWidthFor(format) * scale;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: format.height * scale),
      child: Padding(
        padding: EdgeInsets.only(
          left: margins.left * scale,
          top: margins.top * scale,
          bottom: margins.bottom * scale,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              foregroundPainter: const TicketCutPainter(),
              child: SizedBox(
                width: block,
                child: TicketPaper(
                  lines: lines,
                  logoBand: logoBand,
                  width: block,
                ),
              ),
            ),
            Text(
              cutNotice,
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.identifier.copyWith(
                fontSize:
                    TicketBlockGeometry.fontSizeFor(
                      TicketBlockGeometry.textWidthFor(format),
                    ) *
                    scale,
                color: AppColors.finReceiptCut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La feuille blanche posée sur le bureau, son ombre légère.
class TicketPaperFrame extends StatelessWidget {
  final double width;
  final Widget child;

  const TicketPaperFrame({super.key, required this.width, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      boxShadow: [
        BoxShadow(
          color: AppColors.finReceiptPaperShadow,
          blurRadius: AppDimensions.finReceiptInset,
          offset: Offset(0, AppDimensions.finReceiptEdge),
        ),
      ],
    ),
    child: child,
  );
}
