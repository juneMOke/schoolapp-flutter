import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';

SchoolClassDays _days({
  String today = '2026-09-04',
  Set<String> closed = const {},
}) => SchoolClassDays(
  years: const [SchoolYearBounds(start: '2026-09-01', end: '2027-07-02')],
  closedDays: closed,
  today: today,
);

void main() {
  test('la maquette : 4 jours de classe au vendredi 4 septembre', () {
    expect(_days().heldIn('2026-09'), [
      '2026-09-01',
      '2026-09-02',
      '2026-09-03',
      '2026-09-04',
    ]);
    expect(_days().of('2026-09'), hasLength(22));
  });

  test('un jour fermé n’est plus un jour de classe', () {
    final days = _days(closed: {'2026-09-02'});
    expect(days.isClassDay('2026-09-02'), isFalse);
    expect(days.heldIn('2026-09'), hasLength(3));
  });

  test('août est hors de l’année', () {
    expect(_days().of('2026-08'), isEmpty);
    expect(_days().closableFrom('2026-08'), isNull);
  });

  group('clôture au dernier jour de classe', () {
    test('octobre finit un samedi : le vendredi 30', () {
      expect(_days().closableFrom('2026-10'), '2026-10-30');
    });

    test('décembre avant les vacances', () {
      final closed = {for (var d = 19; d <= 31; d++) '2026-12-$d'};
      expect(_days(closed: closed).closableFrom('2026-12'), '2026-12-18');
    });

    test('un mois de l’année sans jour de classe : son dernier jour', () {
      final closed = {
        for (final day in SchoolDayCalendar.daysOf('2027-04')) day,
      };
      expect(_days(closed: closed).closableFrom('2027-04'), '2027-04-30');
    });
  });

  test('la semaine commence le lundi', () {
    expect(SchoolClassDays.weekStartOf('2026-09-04'), '2026-08-31');
    expect(SchoolClassDays.weekStartOf('2026-09-06'), '2026-08-31');
    expect(SchoolClassDays.weekStartOf('2026-09-07'), '2026-09-07');
  });
}
