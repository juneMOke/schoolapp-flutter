import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_grid.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';

/// Le jeu de données des maquettes : une école inventée, l'année 2026-2027.
/// Dimanche 27 décembre 2026, midi à Kinshasa.
final DateTime sampleNow = DateTime.utc(2026, 12, 27, 11);
final DateTime sampleThisWeek = DateTime.utc(2026, 12, 21);
final DateTime sampleResumption = DateTime.utc(2027, 1, 11);

TimetableClassOption _class(
  String id,
  String name,
  String level,
  String room, {
  bool published = true,
  bool draft = false,
}) => TimetableClassOption(
  classroomId: id,
  name: name,
  cycleCode: 'SEC',
  cycleName: 'Secondaire',
  levelCode: level,
  levelName: level,
  room: room,
  isPublished: published,
  hasDraft: draft,
);

final sampleClasses = [
  _class('7a', '7e CTEB A', '7e CTEB', 'Salle 12'),
  _class('7b', '7e CTEB B', '7e CTEB', 'Salle 14'),
  _class('7c', '7e CTEB C', '7e CTEB', 'Salle 15', published: false),
  _class('8a', '8e CTEB A', '8e CTEB', 'Salle 21'),
  _class(
    '8b',
    '8e CTEB B',
    '8e CTEB',
    'Salle 22',
    published: false,
    draft: true,
  ),
];

const sampleCycles = [
  TimetableCycle(code: 'PRI', name: 'Primaire'),
  TimetableCycle(code: 'SEC', name: 'Secondaire'),
];

const _times = [
  ('07:30', '08:20'),
  ('08:20', '09:10'),
  ('09:10', '10:00'),
  ('10:20', '11:10'),
  ('11:10', '12:00'),
  ('12:00', '12:50'),
];

final sampleSlots = [
  for (final (i, (start, end)) in _times.indexed)
    TimeSlot(
      id: 's$i',
      order: i + 1,
      startTime: '$start:00',
      endTime: '$end:00',
    ),
];

const _lang = ('lang', 'Langues', 1);
const _sci = ('sci', 'Sciences', 2);
const _soc = ('soc', 'Univers social & environnement', 3);
const _dev = ('dev', 'Développement personnel', 4);

/// Code, branche, heures, domaine, enseignant.
const _branches = [
  ('ma', 'Mathématiques', 6, _sci, 'kashala', 'Mme Kashala Ngalula'),
  ('fr', 'Français', 5, _lang, 'ilunga', 'M. Ilunga Mpiana'),
  ('an', 'Anglais', 3, _lang, 'mbuyi', 'M. Mbuyi Kanku'),
  ('sc', 'Sciences', 4, _sci, 'banza', 'Mme Banza Mujinga'),
  ('te', 'Technologie', 2, _sci, 'kalala', 'M. Kalala Tshimanga'),
  ('in', 'Informatique', 2, _sci, 'kalala', 'M. Kalala Tshimanga'),
  ('hi', 'Histoire', 2, _soc, 'lukusa', 'Mme Lukusa Mbombo'),
  ('ge', 'Géographie', 2, _soc, 'lukusa', 'Mme Lukusa Mbombo'),
  ('ec', 'Éducation civique et morale', 1, _soc, 'lukusa', 'Mme Lukusa Mbombo'),
  ('ep', 'Éducation physique', 2, _dev, 'mukendi', 'M. Mukendi Ilunga'),
  ('re', 'Religion', 1, _dev, 'ngoy', 'Abbé Ngoy Kasongo'),
];

/// Le programme d'une classe ; [hours] faux : aucun volume connu.
List<TimetableCourse> sampleProgramme(
  String classroomId, {
  bool hours = true,
  (String, String)? mathTeacher,
}) => [
  for (final (code, label, weekly, domain, teacherId, teacher) in _branches)
    TimetableCourse(
      coursId: '$classroomId-$code',
      classroomId: classroomId,
      branchId: code,
      branchLabel: label,
      domainId: domain.$1,
      domainLabel: domain.$2,
      domainOrder: domain.$3,
      teacherId: code == 'ma' && mathTeacher != null
          ? mathTeacher.$1
          : teacherId,
      teacherLabel: code == 'ma' && mathTeacher != null
          ? mathTeacher.$2
          : teacher,
      weeklyHours: hours ? weekly : null,
    ),
];

/// Une ligne par jour, un code par créneau, `-` pour un créneau libre.
List<ClassTimetableCell> sampleCells(
  TimetableClassOption classroom,
  List<TimetableCourse> programme,
  List<String> days, {
  bool draft = false,
}) {
  final byCode = {for (final c in programme) c.branchId: c};
  return [
    for (final (d, line) in days.indexed)
      for (final (s, code) in line.split(' ').indexed)
        if (byCode[code] case final course?)
          ClassTimetableCell(
            id: '${classroom.classroomId}-${Weekday.values[d].wire}-$s',
            classroomId: classroom.classroomId,
            classroomLabel: classroom.name,
            status: draft
                ? TimetableCellStatus.draft
                : TimetableCellStatus.published,
            draftId: draft ? 'draft' : null,
            day: Weekday.values[d],
            slotId: 's$s',
            range: MinuteRange.fromClocks(
              sampleSlots[s].startTime,
              sampleSlots[s].endTime,
            )!,
            coursId: course.coursId,
            teacherId: course.teacherId,
            subjectLabel: course.branchLabel,
            teacherLabel: course.teacherLabel,
          ),
  ];
}

const week7a = [
  'ma ma fr - an ep',
  'te ge fr - sc re',
  '- fr ma sc hi ec',
  'te in fr an ma ep',
  'fr an sc ma hi in',
  'ma sc ge - - -',
];
const week7b = [
  'sc hi ma ma fr an',
  'ma fr sc te - ge',
  'fr ma ep an ma re',
  'an sc te fr ge -',
  'ma fr ep in sc -',
  'in ec hi - - -',
];
const week8b = [
  'ma hi - an fr sc',
  '- ep - fr - ge',
  'fr in - ma - -',
  '- an - fr - ma',
  '- fr ma - - sc',
  'te - - - - -',
];

/// Les cours de la 7e CTEB B : ses mathématiques ont un autre enseignant.
List<ClassTimetableCell> cells7b() => sampleCells(
  sampleClasses[1],
  sampleProgramme('7b', mathTeacher: ('kabeya', 'M. Kabeya Mulumba')),
  week7b,
);

List<TeacherBooking> bookingsOf(
  List<ClassTimetableCell> cells, {
  bool draft = false,
}) => [
  for (final c in cells)
    TeacherBooking(
      teacherId: c.teacherId!,
      day: c.day,
      range: c.range,
      classroomId: c.classroomId,
      classroomLabel: c.classroomLabel,
      isDraft: draft,
    ),
];

const _grid = TimeGrid(
  id: 'g',
  name: 'Secondaire',
  isDefault: true,
  recess: MinuteRange(600, 620),
);

/// La 7e CTEB A publiée, 30 h sur 30.
ClassTimetableView published7a({
  bool hours = true,
  List<TeacherBooking> bookings = const [],
  List<String> week = week7a,
  DateTime? publishedAt,
}) {
  final programme = sampleProgramme('7a', hours: hours);
  return ClassTimetableView(
    classroom: sampleClasses[0],
    grid: _grid,
    slots: sampleSlots,
    header: ClassTimetableHeader(
      id: 'h7a',
      classroomId: '7a',
      academicYearId: 'y',
      revision: 4,
      publishedVersion: 2,
      publishedAt: publishedAt ?? DateTime.utc(2026, 3, 2, 8, 14),
      publishedBy: const TimetableActor(
        name: 'Mme Mavinga',
        role: 'ACADEMIC_ADMIN',
      ),
    ),
    published: sampleCells(sampleClasses[0], programme, week),
    draft: const [],
    programme: programme,
    othersKnown: true,
    bookings: bookings,
  );
}

/// La 8e CTEB B en brouillon jamais publié, 18 h sur 30.
ClassTimetableView draft8b({
  List<String> week = week8b,
  List<TeacherBooking>? bookings,
  bool pending = false,
  bool othersKnown = true,
}) {
  final programme = sampleProgramme(
    '8b',
    mathTeacher: ('kabeya', 'M. Kabeya Mulumba'),
  );
  return ClassTimetableView(
    classroom: sampleClasses[4],
    grid: _grid,
    slots: sampleSlots,
    header: ClassTimetableHeader(
      id: 'h8b',
      classroomId: '8b',
      academicYearId: 'y',
      revision: 1,
      draftId: 'draft',
      draftUpdatedAt: DateTime.utc(2026, 12, 26, 15, 40),
    ),
    published: const [],
    draft: sampleCells(sampleClasses[4], programme, week, draft: true),
    programme: programme,
    othersKnown: othersKnown,
    bookings: bookings ?? bookingsOf(published7a().published),
    hasPending: pending,
  );
}

/// Une classe sans séance : [slots] et [programme] faux, ni l'un ni l'autre.
ClassTimetableView empty7c({bool slots = true, bool programme = true}) =>
    ClassTimetableView(
      classroom: sampleClasses[2],
      grid: _grid,
      slots: slots ? sampleSlots : const [],
      header: null,
      published: const [],
      draft: const [],
      programme: programme ? sampleProgramme('7c') : const [],
      othersKnown: true,
    );

CalendarElement _element(
  String id,
  CalendarNature nature,
  String title,
  DateTime from, [
  DateTime? to,
]) => CalendarElement(
  id: id,
  source: CalendarSource.national,
  nature: nature,
  title: title,
  startDate: from,
  endDate: to ?? from,
);

final sampleElements = [
  _element(
    'exam',
    CalendarNature.exam,
    'Examens du premier semestre',
    DateTime.utc(2026, 12, 21),
    DateTime.utc(2026, 12, 30),
  ),
  _element(
    'xmas',
    CalendarNature.publicHoliday,
    'Noël',
    DateTime.utc(2026, 12, 25),
  ),
  _element(
    'hol',
    CalendarNature.holidayBreak,
    'Vacances de Noël',
    DateTime.utc(2026, 12, 31),
    DateTime.utc(2027, 1, 10),
  ),
  _element(
    'heroes',
    CalendarNature.publicHoliday,
    'Héros nationaux — L.-D. Kabila',
    DateTime.utc(2027, 1, 16),
  ),
];

final sampleCalendar = SchoolCalendar(
  id: 'cal',
  yearLabel: '2026-2027',
  status: CalendarStatus.published,
  startDate: DateTime.utc(2026, 9, 7),
  endDate: DateTime.utc(2027, 7, 2),
  framework: FrameworkState.integrated,
  revision: 1,
);

ClassCalendarWeek sampleWeek(DateTime monday) => ClassCalendarWeek(
  days: DaysBetween.compute(
    from: monday,
    to: CalendarDays.addDays(monday, 6),
    elements: sampleElements,
  ),
  calendar: sampleCalendar,
);

/// L'écran prêt sur [view] ; [week] `null` : la reprise des cours.
ClassTimetableState sampleState(
  ClassTimetableView? view, {
  DateTime? week,
  ClassTimetableMode? mode,
  Weekday? day,
  int undoDepth = 0,
  String? classroomId,
}) => ClassTimetableState(
  status: ClassTimetableStatus.ready,
  options: sampleClasses,
  cycles: sampleCycles,
  classroomId: classroomId ?? view?.classroom.classroomId,
  view: view,
  week: week,
  mode: mode,
  day: day,
  resumption: view == null ? null : sampleResumption,
  nextLessonDay: view == null ? null : sampleResumption,
  currentWeek: sampleWeek(sampleThisWeek),
  calendar: sampleWeek(week ?? sampleResumption),
  undoDepth: undoDepth,
);
