import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

/// Ce qu'il faut écrire pour revenir au brouillon de [view] après [changes] :
/// le cours qui était dans chaque case touchée, ou rien.
List<CellChange> inverseOf(ClassTimetableView view, List<CellChange> changes) {
  final courses = {for (final c in view.programme) c.coursId: c};
  final cells = {
    for (final c in view.draft)
      if (!c.isEmpty) (c.day, c.slotId): c,
  };
  return [
    for (final change in changes)
      if (cells[(change.day, change.slot.id)] case final cell?) ...[
        if (cell.coursId != change.course?.coursId)
          CellChange(
            change.day,
            change.slot,
            courses[cell.coursId] ?? _outOfProgramme(cell),
          ),
      ] else if (change.course != null)
        CellChange(change.day, change.slot, null),
  ];
}

/// Un cours sorti du programme n'y est plus lisible : la case le porte encore.
TimetableCourse _outOfProgramme(ClassTimetableCell cell) => TimetableCourse(
  coursId: cell.coursId!,
  classroomId: cell.classroomId,
  branchId: '',
  branchLabel: cell.subjectLabel ?? '',
  teacherId: cell.teacherId,
  teacherLabel: cell.teacherLabel,
);
