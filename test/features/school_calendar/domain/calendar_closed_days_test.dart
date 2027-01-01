import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_closed_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_label.dart';

DateTime _day(Object? raw) => CalendarDays.tryParse(raw as String)!;

/// Les jours fermés du registre du personnel et de Mon journal, sur le fichier du serveur
/// (`src/test/resources/calendar/closed-days-vectors.json`), copié tel quel.
void main() {
  final cases =
      ((jsonDecode(
                    File(
                      'test/fixtures/calendar/closed-days-vectors.json',
                    ).readAsStringSync(),
                  )
                  as Map)['cases']
              as List)
          .cast<Map<String, dynamic>>();

  test('le fichier porte ses 12 cas', () => expect(cases, hasLength(12)));

  for (final c in cases) {
    test('${c['name']}', () {
      final input = c['input'] as Map<String, dynamic>;
      final elements = CalendarReplacements.resolve([
        for (final e
            in (input['elements'] as List).cast<Map<String, dynamic>>())
          CalendarElement(
            id: e['id'] as String,
            source: CalendarSource.values.firstWhere(
              (s) => s.wire == e['source'],
            ),
            nature: CalendarNature.values.firstWhere(
              (n) => n.wire == e['nature'],
            ),
            title: e['id'] as String,
            startDate: _day(e['startDate']),
            endDate: _day(e['endDate']),
            scope: CalendarScope.parse(e['scope'] as String?),
            replaces: e['replaces'] as String?,
          ),
      ]);
      final cycles = [
        for (final g in (input['cycles'] as List).cast<Map<String, dynamic>>())
          (
            code: g['cycleCode'] as String,
            rhythm: PeriodRhythm.fromWire(g['rhythm'] as String?),
          ),
      ];
      final from = _day(input['from']);
      final to = _day(input['to']);
      expect([
        for (var i = 0; i <= CalendarDays.between(from, to); i++)
          if (CalendarClosedDays.closes(
            CalendarDays.addDays(from, i),
            elements: elements,
            cycles: cycles,
          ))
            CalendarDays.format(CalendarDays.addDays(from, i)),
      ], c['expected']);
    });
  }

  group('le libellé d’une année (YearLabels du serveur)', () {
    for (final (name, start, expected) in [
      ('Année 2025-2026', '2025-09-01', '2025-2026'),
      ('MONT_AMBA_2026-2027', '2026-09-07', '2026-2027'),
      ('Promo 2024-2026 puis 2026-2027', '2026-09-07', '2026-2027'),
      ('Année scolaire en cours', '2026-09-07', '2026-2027'),
      ('2024-2026', '2026-01-15', '2025-2026'),
      ('2026–2027', '2026-07-01', '2026-2027'),
    ]) {
      test('« $name », début $start', () {
        expect(SchoolYearLabel.of(name: name, start: _day(start)), expected);
      });
    }
  });
}
