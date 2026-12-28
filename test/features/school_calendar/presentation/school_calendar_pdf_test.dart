import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_periods.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf.dart';

import 'calendar_2026_fixture.dart';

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
}
