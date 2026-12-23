import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';

/// Une bande en points d'imprimante (logo de l'école, QR de vérification),
/// à ses proportions.
class TicketBandImage extends StatelessWidget {
  final TicketLogoBand band;
  final double width;

  const TicketBandImage({super.key, required this.band, required this.width});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(width, width * band.heightDots / band.widthDots),
      painter: _BandPainter(band),
    ),
  );
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.band);

  final TicketLogoBand band;

  /// Les traits d'encre, regroupés par suites horizontales de points noirs.
  late final Path _ink = _inkOf(band);

  static Path _inkOf(TicketLogoBand band) {
    final path = Path();
    for (var y = 0; y < band.heightDots; y++) {
      int? start;
      for (var x = 0; x <= band.widthDots; x++) {
        // Convention PNG : 1 = blanc, 0 = encre.
        final ink =
            x < band.widthDots &&
            (band.bits[y * band.bytesPerRow + (x >> 3)] >> (7 - (x & 7))) & 1 ==
                0;
        if (ink) {
          start ??= x;
        } else if (start != null) {
          path.addRect(
            Rect.fromLTRB(
              start.toDouble(),
              y.toDouble(),
              x.toDouble(),
              y + 1.0,
            ),
          );
          start = null;
        }
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / band.widthDots)
      ..drawPath(_ink, Paint()..color = AppColors.finReceiptPaperInk)
      ..restore();
  }

  @override
  bool shouldRepaint(_BandPainter old) => !identical(old.band, band);
}

/// Les traits de coupe du ticket sur sa page A4 : pointillés en haut et en
/// bas, filets sur les côtés.
class TicketCutPainter extends CustomPainter {
  const TicketCutPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.finReceiptCut
      ..strokeWidth = AppDimensions.finReceiptDotSize / 2;
    const dash = AppDimensions.finReceiptEdge;
    for (var x = 0.0; x < size.width; x += 2 * dash) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas
        ..drawLine(Offset(x, 0), Offset(end, 0), paint)
        ..drawLine(Offset(x, size.height), Offset(end, size.height), paint);
    }
    canvas
      ..drawLine(Offset.zero, Offset(0, size.height), paint)
      ..drawLine(Offset(size.width, 0), size.bottomRight(Offset.zero), paint);
  }

  @override
  bool shouldRepaint(TicketCutPainter old) => false;
}

/// Le « bureau » gris-bleu à points sur lequel le papier est posé.
class TicketDeskPainter extends CustomPainter {
  const TicketDeskPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.finReceiptDesk,
    );
    final dot = Paint()..color = AppColors.finReceiptDeskDot;
    const step = AppDimensions.finReceiptDotStep;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), AppDimensions.finReceiptDotSize, dot);
      }
    }
  }

  @override
  bool shouldRepaint(TicketDeskPainter old) => false;
}
