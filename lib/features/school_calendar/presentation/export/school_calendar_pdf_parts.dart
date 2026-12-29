import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf_style.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';

/// L'école et l'année à gauche, les bornes et la version à droite ; la
/// mention « BROUILLON » encadrée d'une version non publiée.
class SchoolCalendarPdfHeader extends pw.StatelessWidget {
  final SchoolCalendarPdfLabels labels;

  SchoolCalendarPdfHeader(this.labels);

  @override
  pw.Widget build(pw.Context context) => pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 6),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(color: calendarPdfTitle, width: 1.2),
      ),
    ),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                labels.schoolName,
                style: calendarPdfBold(8, calendarPdf(AppColors.terreCuite)),
              ),
              pw.Text(
                labels.title,
                style: calendarPdfBold(15, calendarPdfTitle),
              ),
            ],
          ),
        ),
        if (labels.draftStamp case final stamp?)
          pw.Container(
            margin: const pw.EdgeInsets.symmetric(horizontal: 12),
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: calendarPdf(AppColors.terreCuite)),
              borderRadius: pw.BorderRadius.circular(3),
            ),
            child: pw.Text(
              stamp,
              style: calendarPdfBold(11, calendarPdf(AppColors.terreCuite)),
            ),
          ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              labels.range,
              style: pw.TextStyle(fontSize: 8, color: calendarPdfInk),
            ),
            pw.Text(
              labels.publishedOn,
              style: pw.TextStyle(fontSize: 8, color: calendarPdfInk),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Les mois en cadres, quatre par rangée, puis la légende dans un cadre en
/// tirets.
class SchoolCalendarPdfMonths extends pw.StatelessWidget {
  final List<DateTime> months;
  final List<CalendarElement> elements;
  final SchoolCalendarPdfLabels labels;

  SchoolCalendarPdfMonths({
    required this.months,
    required this.elements,
    required this.labels,
  });

  static const _perRow = 4;
  static const _gap = 6.0;

  @override
  pw.Widget build(pw.Context context) {
    final cells = <pw.Widget>[
      for (final month in months) _month(month),
      _legend(),
    ];
    while (cells.length % _perRow != 0) {
      cells.add(pw.SizedBox());
    }
    return pw.Column(
      children: [
        for (var r = 0; r < cells.length; r += _perRow)
          pw.Expanded(
            child: pw.Padding(
              padding: pw.EdgeInsets.only(top: r == 0 ? 0 : _gap),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < _perRow; c++) ...[
                    if (c > 0) pw.SizedBox(width: _gap),
                    pw.Expanded(child: cells[r + c]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  pw.Widget _month(DateTime month) {
    final last = DateTime.utc(month.year, month.month + 1, 0);
    final days = DaysBetween.compute(from: month, to: last, elements: elements);
    final cells = <pw.Widget>[
      for (var i = DateTime.monday; i < month.weekday; i++) pw.SizedBox(),
      for (final day in days) _day(day),
    ];
    while (cells.length % 7 != 0) {
      cells.add(pw.SizedBox());
    }
    pw.Widget row(List<pw.Widget> children) => pw.Row(
      children: [
        for (final child in children)
          pw.Expanded(
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(0.5),
              child: child,
            ),
          ),
      ],
    );
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: calendarPdfLine, width: 0.7),
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            labels.monthName(month),
            style: calendarPdfBold(7.5, calendarPdfTitle),
          ),
          row([
            for (final initial in labels.weekdayInitials)
              pw.Text(
                initial,
                textAlign: pw.TextAlign.center,
                style: calendarPdfBold(5, calendarPdfMuted),
              ),
          ]),
          for (var r = 0; r < cells.length; r += 7)
            row(cells.sublist(r, r + 7)),
        ],
      ),
    );
  }

  pw.Widget _day(CalendarDay day) {
    final nature = day.topNature;
    final ink = nature == null
        ? CalendarDays.isWeekend(day.date)
              ? calendarPdfMuted
              : calendarPdfInk
        : nature == CalendarNature.assessment
        ? calendarPdfInk
        : PdfColors.white;
    return pw.Container(
      height: 11,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: nature == null ? null : calendarPdf(nature.tone.tone),
        borderRadius: pw.BorderRadius.circular(1.5),
      ),
      child: pw.Text('${day.date.day}', style: calendarPdfBold(6, ink)),
    );
  }

  pw.Widget _legend() => pw.Container(
    padding: const pw.EdgeInsets.all(5),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(
        color: calendarPdfLine,
        width: 0.7,
        style: const pw.BorderStyle(pattern: [3, 2]),
      ),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final nature in CalendarNature.values)
          if (nature != CalendarNature.period)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Row(
                children: [
                  pw.Container(
                    width: 7,
                    height: 7,
                    color: calendarPdf(nature.tone.tone),
                  ),
                  pw.SizedBox(width: 4),
                  pw.Text(
                    labels.natureName(nature),
                    style: pw.TextStyle(fontSize: 7, color: calendarPdfInk),
                  ),
                ],
              ),
            ),
      ],
    ),
  );
}
