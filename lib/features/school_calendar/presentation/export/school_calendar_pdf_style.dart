import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les teintes et la graisse de la page imprimée d'un calendrier.
PdfColor calendarPdf(Color color) => PdfColor.fromInt(color.toARGB32());

final calendarPdfMuted = calendarPdf(AppColors.textMuted);
final calendarPdfInk = calendarPdf(AppColors.textPrimary);
final calendarPdfTitle = calendarPdf(AppColors.bleuProfond);
final calendarPdfLine = calendarPdf(AppColors.border);

pw.TextStyle calendarPdfBold(double size, PdfColor color) =>
    pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: color);
