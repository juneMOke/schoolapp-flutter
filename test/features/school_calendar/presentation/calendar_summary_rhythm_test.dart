import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/calendar_summary.dart';

/// Le cadre réel porte chaque élément une fois par rythme (contrat F4a, F4b).
void main() {
  CalendarElement item(
    String id,
    CalendarNature nature, {
    CalendarScope scope = const SchoolScope(),
    PeriodRhythm? rhythm,
    int? period,
    int? sub,
  }) => CalendarElement(
    id: id,
    source: CalendarSource.national,
    nature: nature,
    title: id,
    startDate: DateTime.utc(2026, 9, 1),
    endDate: DateTime.utc(2026, 9, 2),
    scope: scope,
    rhythm: rhythm,
    periodOrder: period,
    subPeriodOrder: sub,
  );

  List<CalendarElement> cadre() => [
    for (final (rhythm, count) in [
      (PeriodRhythm.semester, 2),
      (PeriodRhythm.trimester, 3),
    ]) ...[
      for (var p = 1; p <= count; p++) ...[
        for (final sub in [null, 1, 2])
          item(
            '${rhythm.wire}-$p-$sub',
            CalendarNature.period,
            scope: RhythmScope(rhythm),
            rhythm: rhythm,
            period: p,
            sub: sub,
          ),
      ],
      item(
        'ex-${rhythm.wire}',
        CalendarNature.exam,
        scope: RhythmScope(rhythm),
      ),
      item(
        'conge-${rhythm.wire}',
        CalendarNature.holidayBreak,
        scope: RhythmScope(rhythm),
      ),
    ],
    item('noel', CalendarNature.publicHoliday),
    item('enafep', CalendarNature.exam, scope: const CatalogLevelScope(['P6'])),
  ];

  CalendarSummary summary(PeriodRhythm? rhythm) => CalendarSummary(
    elements: resolveCalendarElements(
      national: cadre(),
      events: const [],
      rhythm: rhythm,
    ),
  );

  test('un seul rythme compte, toutes natures confondues', () {
    final semester = summary(PeriodRhythm.semester);
    expect(semester.countOf(CalendarNature.period), 4);
    expect(semester.countOf(CalendarNature.exam), 2);
    expect(semester.countOf(CalendarNature.holidayBreak), 1);
    // 4 périodes, 1 examen du rythme, l'ENAFEP, 1 congé, 1 férié.
    expect(semester.nationalCount, 8);
    expect(summary(PeriodRhythm.trimester).countOf(CalendarNature.period), 6);
  });

  test('les semestres restent connus, sans être comptés ni dessinés', () {
    final semester = summary(PeriodRhythm.semester);
    expect(semester.elements.where((e) => e.periodOrder != null), hasLength(6));
    expect(semester.shown.where((e) => e.periodOrder != null), hasLength(4));
  });

  test('sans rythme déclaré, rien n’est écarté', () {
    expect(summary(null).countOf(CalendarNature.period), 10);
  });
}
