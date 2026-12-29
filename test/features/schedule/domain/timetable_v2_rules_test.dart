import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/lessons_resumption.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/domain/services/teacher_elsewhere.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_undo.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';

CalendarElement _event(CalendarNature nature, DateTime from, DateTime to) =>
    CalendarElement(
      id: '$nature$from',
      source: CalendarSource.national,
      nature: nature,
      title: nature.name,
      startDate: from,
      endDate: to,
    );

List<CalendarDay> _year(List<CalendarElement> elements) => DaysBetween.compute(
  from: DateTime.utc(2026, 12, 1),
  to: DateTime.utc(2027, 1, 31),
  elements: elements,
);

void main() {
  group('la reprise des cours (F6)', () {
    final weekdays = Weekday.values.toSet();
    final christmas = [
      _event(
        CalendarNature.exam,
        DateTime.utc(2026, 12, 21),
        DateTime.utc(2026, 12, 30),
      ),
      _event(
        CalendarNature.holidayBreak,
        DateTime.utc(2026, 12, 31),
        DateTime.utc(2027, 1, 10),
      ),
    ];

    test('la semaine en cours, si la classe y a encore un jour de cours', () {
      expect(
        LessonsResumption.weekOf(
          today: DateTime.utc(2026, 12, 9),
          days: _year(christmas),
          lessonDays: weekdays,
        ),
        DateTime.utc(2026, 12, 7),
      );
    });

    test('après les examens puis les vacances', () {
      expect(
        LessonsResumption.weekOf(
          today: DateTime.utc(2026, 12, 27),
          days: _year(christmas),
          lessonDays: weekdays,
        ),
        DateTime.utc(2027, 1, 11),
      );
    });

    test('une semaine ouverte où la classe n’a pas de séance ne compte pas', () {
      // Seul le samedi 16 janvier, férié, porte une séance : la reprise est le
      // samedi suivant.
      final days = _year([
        ...christmas,
        _event(
          CalendarNature.publicHoliday,
          DateTime.utc(2027, 1, 16),
          DateTime.utc(2027, 1, 16),
        ),
      ]);
      expect(
        LessonsResumption.weekOf(
          today: DateTime.utc(2026, 12, 27),
          days: days,
          lessonDays: {Weekday.sat},
        ),
        DateTime.utc(2027, 1, 18),
      );
    });

    test('aucune semaine : rien, pas une semaine inventée', () {
      expect(
        LessonsResumption.weekOf(
          today: DateTime.utc(2026, 12, 27),
          days: _year(christmas),
          lessonDays: const {},
        ),
        isNull,
      );
      expect(
        LessonsResumption.weekOf(
          today: DateTime.utc(2027, 2, 3),
          days: _year(christmas),
          lessonDays: weekdays,
        ),
        isNull,
      );
    });
  });

  group('« enseigne aussi en »', () {
    TeacherBooking booking(String classroom, int slot, {bool draft = false}) =>
        TeacherBooking(
          teacherId: 'k',
          day: Weekday.mon,
          range: MinuteRange(450 + slot * 50, 500 + slot * 50),
          classroomId: classroom,
          classroomLabel: classroom,
          isDraft: draft,
        );

    test('une séance vaut une heure ; un brouillon ne compte pas', () {
      final hours = TeacherElsewhere.of('k', [
        booking('8e', 0),
        booking('7e B', 1),
        booking('7e B', 2),
        booking('7e C', 3, draft: true),
      ]);
      expect(
        [for (final h in hours) (h.classroomLabel, h.hours)],
        [('7e B', 2), ('8e', 1)],
      );
      expect(TeacherElsewhere.of(null, [booking('8e', 0)]), isEmpty);
    });
  });

  group('« Annuler » sur 30 pas (F5)', () {
    test('le 31e retour n’existe pas : le plus ancien pas est tombé', () {
      final undo = TimetableUndo<int>();
      for (var i = 1; i <= 31; i++) {
        undo.push([i]);
      }
      expect(undo.length, 30);
      final back = [for (var i = 0; i < 30; i++) undo.pop()!.single];
      expect(back.first, 31);
      expect(back.last, 2);
      expect(undo.pop(), isNull);
    });

    test('un geste sans effet n’est pas un pas', () {
      final undo = TimetableUndo<int>()..push(const []);
      expect(undo.length, 0);
    });
  });

  group('volumes non conformes', () {
    CourseVolume volume(int placed, int? planned) =>
        CourseVolume(coursId: 'c', placed: placed, planned: planned);

    test('manque et excès comptent, le compte juste non', () {
      expect(
        PlacedHours.nonConforming([volume(1, 2), volume(2, 2), volume(3, 2)]),
        [volume(1, 2), volume(3, 2)],
      );
    });

    test('un seul volume inconnu : rien n’est dit non conforme (ET29)', () {
      expect(
        PlacedHours.nonConforming([volume(1, 2), volume(1, null)]),
        isEmpty,
      );
    });
  });
}
