import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:school_app_flutter/core/export/app_pdf_fonts.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf_key_dates.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf_style.dart';

/// Les textes de la page, résolus par l'écran (l10n, dates locales).
class SchoolCalendarPdfLabels {
  final String schoolName;
  final String title;
  final String range;
  final String publishedOn;

  /// « BROUILLON » en tête d'une version non publiée ; `null` sinon.
  final String? draftStamp;
  final String keyDatesTitle;
  final String nationalNote;
  final String printedOn;
  final String brand;
  final List<String> weekdayInitials;
  final String Function(DateTime month) monthName;
  final String Function(CalendarNature nature) natureName;
  final String Function(CalendarElement element) dates;

  /// L'intitulé : « P1 · 1er semestre » pour une période.
  final String Function(CalendarElement element) elementTitle;

  /// Ce que l'élément concerne, s'il ne concerne pas toute l'école.
  final String? Function(CalendarElement element)? scopeName;

  const SchoolCalendarPdfLabels({
    required this.schoolName,
    required this.title,
    required this.range,
    required this.publishedOn,
    required this.keyDatesTitle,
    required this.nationalNote,
    required this.printedOn,
    required this.brand,
    required this.weekdayInitials,
    required this.monthName,
    required this.natureName,
    required this.dates,
    required this.elementTitle,
    this.draftStamp,
    this.scopeName,
  });
}

/// La page imprimée d'un calendrier (CAL-R17) : A4 paysage,
/// les mois de l'année en mini-mois colorés comme la vue Année (CAL-R15), la
/// légende des natures et les dates clés (périodes, examens, congés, fériés).
///
/// Composée sur l'appareil (K14) : elle s'imprime hors ligne, à partir de la
/// version enregistrée. Déterministe : mêmes éléments, même page.
class SchoolCalendarPdf {
  const SchoolCalendarPdf._();

  static Future<Uint8List> build({
    required DateTime startDate,
    required DateTime endDate,
    required List<CalendarElement> elements,
    required SchoolCalendarPdfLabels labels,
  }) async {
    final fonts = await AppPdfFonts.load();
    final theme = pw.ThemeData.withFont(base: fonts.body, bold: fonts.bodyBold);
    final months = [
      for (
        var m = DateTime.utc(startDate.year, startDate.month);
        !m.isAfter(endDate);
        m = DateTime.utc(m.year, m.month + 1)
      )
        m,
    ];
    final keyDates = [
      for (final e in elements)
        // Un élément national remplacé y paraît à ses dates de l'école.
        if (e.isNational || e.isReplacement) e,
    ]..sort((a, b) => a.startDate.compareTo(b.startDate));
    final document = pw.Document(theme: theme);
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape.copyWith(
          marginLeft: 10 * PdfPageFormat.mm,
          marginRight: 10 * PdfPageFormat.mm,
          marginTop: 8 * PdfPageFormat.mm,
          marginBottom: 8 * PdfPageFormat.mm,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            SchoolCalendarPdfHeader(labels),
            pw.SizedBox(height: 8),
            pw.Expanded(
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Expanded(
                    flex: 7,
                    child: SchoolCalendarPdfMonths(
                      months: months,
                      elements: elements,
                      labels: labels,
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Expanded(
                    flex: 3,
                    child: SchoolCalendarPdfKeyDates(keyDates, labels),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              '${labels.nationalNote} · ${labels.printedOn} · ${labels.brand}',
              style: pw.TextStyle(fontSize: 7, color: calendarPdfMuted),
            ),
          ],
        ),
      ),
    );
    return document.save();
  }

  /// Le nom du fichier : « calendrier-2025-2026.pdf ».
  static String fileName(String yearLabel) => 'calendrier-$yearLabel.pdf';
}
