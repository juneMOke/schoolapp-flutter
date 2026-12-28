import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_event_validation.dart';

CalendarElement _holiday(
  DateTime day, {
  CalendarSource source = CalendarSource.national,
  CalendarNature nature = CalendarNature.publicHoliday,
  CalendarScope scope = const SchoolScope(),
}) => CalendarElement(
  id: day.toIso8601String(),
  source: source,
  nature: nature,
  title: 'Férié',
  startDate: day,
  endDate: day,
  scope: scope,
);

void main() {
  final christmas = DateTime.utc(2026, 12, 25); // vendredi

  List<CalendarEventError> check(
    DateTime start,
    DateTime end, {
    CalendarNature nature = CalendarNature.exam,
    List<CalendarElement>? national,
    bool isReplacement = false,
  }) => CalendarEventValidation.check(
    title: 'Examen blanc',
    nature: nature,
    startDate: start,
    endDate: end,
    yearStart: DateTime.utc(2026, 9, 7),
    yearEnd: DateTime.utc(2027, 7, 9),
    nationalElements: national ?? [_holiday(christmas)],
    isReplacement: isReplacement,
  ).errors;

  test('un examen du seul jour férié est refusé', () {
    expect(check(christmas, christmas), [CalendarEventError.examOnHoliday]);
  });

  test('une fenêtre qui déborde du férié passe', () {
    expect(
      check(DateTime.utc(2026, 12, 21), DateTime.utc(2026, 12, 30)),
      isEmpty,
    );
  });

  test(
    'férié du samedi plus le dimanche : refusé, le dimanche ne compte pas',
    () {
      final saturday = DateTime.utc(2027, 1, 16);
      expect(
        check(
          saturday,
          DateTime.utc(2027, 1, 17),
          national: [_holiday(saturday)],
        ),
        [CalendarEventError.examOnHoliday],
      );
    },
  );

  test('un examen du seul dimanche férié passe', () {
    final sunday = DateTime.utc(2027, 1, 17);
    expect(check(sunday, sunday, national: [_holiday(sunday)]), isEmpty);
  });

  test('seuls un examen et un férié national sont en cause', () {
    expect(
      check(christmas, christmas, nature: CalendarNature.schoolLife),
      isEmpty,
    );
    expect(
      check(
        christmas,
        christmas,
        national: [_holiday(christmas, nature: CalendarNature.holidayBreak)],
      ),
      isEmpty,
    );
    expect(
      check(
        christmas,
        christmas,
        national: [_holiday(christmas, source: CalendarSource.school)],
      ),
      isEmpty,
    );
  });

  test('un férié d’un seul rythme ne bloque pas', () {
    expect(
      check(
        christmas,
        christmas,
        national: [
          _holiday(christmas, scope: const RhythmScope(PeriodRhythm.semester)),
        ],
      ),
      isEmpty,
    );
  });

  test('le remplacement d’un examen national n’est pas jugé', () {
    expect(check(christmas, christmas, isReplacement: true), isEmpty);
  });
}
