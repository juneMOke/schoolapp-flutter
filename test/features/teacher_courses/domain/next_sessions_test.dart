import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/next_sessions.dart';

void main() {
  TimetableCell cell(String cours) => TimetableCell(
    sessionId: cours,
    coursId: cours,
    classroomId: '',
    classroomLabel: '',
    teacherId: '',
    teacherLabel: '',
    subjectLabel: '',
  );
  final rows = [
    TimetableRow(
      timeSlot: const TimeSlot(
        id: 's2',
        order: 2,
        startTime: '11:10:00',
        endTime: '12:00:00',
      ),
      cells: {Weekday.mon: cell('a'), Weekday.tue: cell('a')},
    ),
    TimetableRow(
      timeSlot: const TimeSlot(
        id: 's1',
        order: 1,
        startTime: '07:30:00',
        endTime: '08:20:00',
      ),
      cells: {Weekday.mon: cell('a'), Weekday.sat: cell('b')},
    ),
  ];
  // Lundi 12 octobre 2026.
  Map<String, dynamic> at(int h, int m, {Set<String> closed = const {}}) =>
      NextSessions.of(
        rows: rows,
        courses: const {'a': 'ca', 'b': 'cb'},
        now: DateTime(2026, 10, 12, h, m),
        closedDays: closed,
      );

  test('la plus proche du jour, quel que soit l’ordre des lignes', () {
    expect(at(6, 0)['ca'], (
      start: DateTime(2026, 10, 12, 7, 30),
      ongoing: false,
    ));
    expect(at(6, 0)['cb'], (
      start: DateTime(2026, 10, 17, 7, 30),
      ongoing: false,
    ));
  });
  test('une séance commencée est en cours jusqu’à sa fin', () {
    expect(at(7, 45)['ca'], (
      start: DateTime(2026, 10, 12, 7, 30),
      ongoing: true,
    ));
    expect(at(8, 20)['ca'], (
      start: DateTime(2026, 10, 12, 11, 10),
      ongoing: false,
    ));
  });
  test('un jour sans cours se saute', () {
    expect(at(12, 0, closed: {'2026-10-13'})['ca'], (
      start: DateTime(2026, 10, 19, 7, 30),
      ongoing: false,
    ));
  });
}
