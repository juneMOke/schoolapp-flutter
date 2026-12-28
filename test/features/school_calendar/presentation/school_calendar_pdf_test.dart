import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_print.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_periods.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf.dart';

import '../../../helpers/capture_bench.dart';
import '../../documents/data/pdf_painted_text.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la page A4 paysage se compose, onze mois et dates clés', () async {
    final bytes = await SchoolCalendarPdf.build(
      startDate: DateTime.utc(2025, 9, 1),
      endDate: DateTime.utc(2026, 7, 3),
      elements: [
        CalendarElement(
          id: 'f',
          source: CalendarSource.national,
          nature: CalendarNature.publicHoliday,
          title: 'Indépendance',
          startDate: DateTime.utc(2026, 6, 30),
          endDate: DateTime.utc(2026, 6, 30),
        ),
      ],
      labels: SchoolCalendarPdfLabels(
        schoolName: 'École La Fontaine',
        title: 'Calendrier scolaire — Année scolaire 2025-2026',
        range: '1 sept. → 3 juil.',
        publishedOn: 'Version publiée le 25 août 2025',
        keyDatesTitle: 'Dates clés',
        nationalNote: 'Note',
        printedOn: 'Imprimé le 10 juin 2026',
        brand: 'ETEELO CONNECT',
        weekdayInitials: const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
        monthName: (m) => '${m.month}/${m.year}',
        natureName: (n) => n.wire,
        elementTitle: (e) => e.title,
        dates: (e) => '30 juin',
      ),
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(SchoolCalendarPdf.fileName('2025-2026'), 'calendrier-2025-2026.pdf');
  });

  // Avec `--dart-define=CAPTURES=<dossier>`, la page s'y écrit.
  test('un brouillon complet se compose, avec sa mention', () async {
    Future<List<int>> page(String? stamp) => SchoolCalendarPdf.build(
      startDate: DateTime.utc(2026, 9, 7),
      endDate: DateTime.utc(2027, 7, 9),
      elements: [
        ...CalendarPeriods.finest(kNational),
        for (final r in schoolEvents()) r.element,
      ],
      labels: SchoolCalendarPdfLabels(
        schoolName: 'École La Fontaine',
        title: 'Année scolaire 2026-2027',
        range: '7 sept. 2026 → 9 juil. 2027',
        publishedOn: 'Brouillon : version non publiée',
        draftStamp: stamp,
        keyDatesTitle: 'Dates clés',
        nationalNote: 'Note',
        printedOn: 'Imprimé le 27 décembre 2026',
        brand: 'ETEELO CONNECT',
        weekdayInitials: const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
        monthName: (m) => '${m.month}/${m.year}',
        natureName: (n) => n.wire,
        elementTitle: (e) => e.title,
        dates: (e) => '${e.startDate.day}/${e.startDate.month}',
        scopeName: (e) => e.scope is SchoolScope ? null : 'Finalistes',
      ),
    );
    final draft = await page('BROUILLON');
    expect(draft.length, isNot((await page(null)).length));
    const folder = String.fromEnvironment('CAPTURES');
    if (folder.isNotEmpty) {
      File('$folder/brouillon.pdf').writeAsBytesSync(draft);
    }
  });

  testWidgets('la page dit les onze mois et les dates clés (AN19)', (
    tester,
  ) async {
    final refused = SchoolEventRecord(
      element: CalendarElement(
        id: 'refus',
        source: CalendarSource.school,
        nature: CalendarNature.holidayBreak,
        title: 'Congé refusé',
        startDate: DateTime.utc(2027, 2, 10),
        endDate: DateTime.utc(2027, 2, 10),
        replaces: 'Noël',
      ),
      calendarId: 'cal-2026-2027',
      clientUpdatedAtMs: 1,
      syncState: RecordSyncState.failed,
    );
    final cubit = await openYear(
      Calendar2026Repository(events: [...schoolEvents(), refused]),
    );
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      YearHost(cubit: cubit),
      size: const Size(1440, 1600),
    );
    final calendar = cubit.state.calendar!;
    final labels = schoolCalendarPdfLabels(
      tester.element(find.byType(YearHost)),
      cubit.state,
      calendar,
    );
    final elements = printedElements(cubit.state, calendar);
    final bytes = await tester.runAsync(
      () => SchoolCalendarPdf.build(
        startDate: calendar.startDate,
        endDate: calendar.endDate,
        elements: elements,
        labels: labels,
      ),
    );
    final text = paintedWords(bytes!).join(' ');
    for (final month in const [
      'Septembre 2026',
      'Octobre 2026',
      'Novembre 2026',
      'Décembre 2026',
      'Janvier 2027',
      'Février 2027',
      'Mars 2027',
      'Avril 2027',
      'Mai 2027',
      'Juin 2027',
      'Juillet 2027',
    ]) {
      expect(text, contains(month));
    }
    expect(text, isNot(contains('Août')));
    for (final e in elements.where((e) => e.isNational)) {
      expect(text, contains(labels.elementTitle(e)));
    }
    expect(text, contains('P1 · 1er semestre'));
    expect(text, isNot(contains('refusé')));
    // A4 paysage, une seule page.
    final raw = String.fromCharCodes(bytes);
    expect(RegExp(r'/Type\s*/Page\b(?!s)').allMatches(raw), hasLength(1));
    final box = RegExp(
      r'/MediaBox\s*\[\s*0 0 ([\d.]+) ([\d.]+)',
    ).firstMatch(raw)!;
    expect(double.parse(box[1]!), closeTo(841.89, 0.1));
    expect(double.parse(box[2]!), closeTo(595.28, 0.1));
  });
}
