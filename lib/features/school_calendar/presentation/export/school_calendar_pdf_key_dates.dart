import 'package:pdf/widgets.dart' as pw;
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf_style.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';

/// Les dates clés : une barre de la nature, les dates, l'intitulé et ce que
/// l'élément concerne. La colonne rétrécit si l'année en compte beaucoup :
/// aucune date ne manque.
class SchoolCalendarPdfKeyDates extends pw.StatelessWidget {
  final List<CalendarElement> elements;
  final SchoolCalendarPdfLabels labels;

  SchoolCalendarPdfKeyDates(this.elements, this.labels);

  @override
  pw.Widget build(pw.Context context) => pw.LayoutBuilder(
    builder: (context, constraints) => pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.topLeft,
      child: pw.SizedBox(
        width: constraints!.maxWidth,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              labels.keyDatesTitle,
              style: calendarPdfBold(8, calendarPdf(AppColors.terreCuite)),
            ),
            pw.SizedBox(height: 3),
            for (final e in elements) _row(e),
          ],
        ),
      ),
    ),
  );

  pw.Widget _row(CalendarElement e) {
    final scope = labels.scopeName?.call(e);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: calendarPdfLine, width: 0.5),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 2,
            height: 9,
            color: calendarPdf(e.nature.tone.tone),
          ),
          pw.SizedBox(width: 4),
          pw.SizedBox(
            width: 68,
            child: pw.Text(
              labels.dates(e),
              style: pw.TextStyle(fontSize: 7, color: calendarPdfInk),
            ),
          ),
          pw.Expanded(
            child: pw.RichText(
              text: pw.TextSpan(
                text: labels.elementTitle(e),
                style: calendarPdfBold(7, calendarPdfInk),
                children: [
                  if (scope != null)
                    pw.TextSpan(
                      text: ' · $scope',
                      style: pw.TextStyle(
                        fontSize: 7,
                        fontWeight: pw.FontWeight.normal,
                        color: calendarPdfMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
