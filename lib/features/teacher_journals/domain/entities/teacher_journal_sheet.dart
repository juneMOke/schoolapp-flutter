import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';

/// Une séance de la fiche, et la leçon que l'enseignant y a rattachée.
class SheetLine extends Equatable {
  final JournalLine line;
  final String? chapter;
  final String? lesson;
  final JournalTaggedLesson? rank;

  const SheetLine({required this.line, this.chapter, this.lesson, this.rank});

  @override
  List<Object?> get props => [line, chapter, lesson, rank];
}

class RemarkReply extends Equatable {
  final String id;
  final String text;
  final DateTime at;

  /// Lue par la direction ; nul : pas encore.
  final DateTime? readAt;

  const RemarkReply({
    required this.id,
    required this.text,
    required this.at,
    this.readAt,
  });

  @override
  List<Object?> get props => [id, text, at, readAt];
}

/// Une remarque de la direction, sur une séance ou sur la journée entière.
class JournalRemark extends Equatable {
  final String id;
  final DateTime date;
  final String? courseId;
  final String? timeSlotId;
  final String text;
  final String? by;
  final DateTime at;

  /// Lue par l'enseignant ; nul : pas encore.
  final DateTime? readAt;
  final List<RemarkReply> replies;

  const JournalRemark({
    required this.id,
    required this.date,
    required this.text,
    required this.at,
    this.courseId,
    this.timeSlotId,
    this.by,
    this.readAt,
    this.replies = const [],
  });

  bool get onWholeDay => timeSlotId == null;

  @override
  List<Object?> get props => [
    id,
    date,
    courseId,
    timeSlotId,
    text,
    by,
    at,
    readAt,
    replies,
  ];
}

class SheetDay extends Equatable {
  final TeacherJournalDay day;
  final List<SheetLine> lines;
  final List<JournalRemark> remarks;

  const SheetDay({
    required this.day,
    this.lines = const [],
    this.remarks = const [],
  });

  DateTime get date => day.date;

  List<JournalRemark> get dayRemarks => [
    for (final r in remarks)
      if (r.onWholeDay) r,
  ];

  List<JournalRemark> remarksOn(JournalLine line) => [
    for (final r in remarks)
      if (r.timeSlotId == line.timeSlotId && r.courseId == line.coursId) r,
  ];

  @override
  List<Object?> get props => [day, lines, remarks];
}

/// Où en est un de ses cours dans le programme.
class SheetCourse extends Equatable {
  final String courseId;
  final String subject;
  final String className;
  final ClassProgress progress;

  const SheetCourse({
    required this.courseId,
    required this.subject,
    required this.className,
    required this.progress,
  });

  @override
  List<Object?> get props => [courseId, subject, className, progress];
}

/// La semaine d'un enseignant, lue par la direction.
class TeacherJournalSheet extends Equatable {
  final DateTime today;
  final DateTime monday;
  final TeacherJournal teacher;
  final List<SheetDay> days;
  final List<SheetCourse> courses;

  const TeacherJournalSheet({
    required this.today,
    required this.monday,
    required this.teacher,
    this.days = const [],
    this.courses = const [],
  });

  SheetDay? on(DateTime? date) => days.where((d) => d.date == date).firstOrNull;

  /// Le jour à montrer : le premier à remplir, sinon à viser, sinon le
  /// dernier passé, sinon le premier qui a cours.
  SheetDay? get openingDay {
    SheetDay? first(JournalDayState state) =>
        days.where((d) => d.day.state == state).firstOrNull;
    final taught = [
      for (final d in days)
        if (d.day.state != JournalDayState.none) d,
    ];
    return first(JournalDayState.incomplete) ??
        first(JournalDayState.complete) ??
        taught.where((d) => !d.date.isAfter(today)).lastOrNull ??
        taught.firstOrNull ??
        days.firstOrNull;
  }

  @override
  List<Object?> get props => [today, monday, teacher, days, courses];
}

/// Une réponse d'enseignant que la direction n'a pas lue.
class UnreadReply extends Equatable {
  final String id;
  final String teacherId;
  final String name;
  final String? sex;
  final DateTime date;
  final String? courseId;
  final String? timeSlotId;
  final String subject;
  final String className;

  /// La remarque à laquelle il répond.
  final String remark;
  final String? remarkBy;
  final String text;
  final DateTime at;

  const UnreadReply({
    required this.id,
    required this.teacherId,
    required this.name,
    required this.date,
    required this.remark,
    required this.text,
    required this.at,
    this.sex,
    this.courseId,
    this.timeSlotId,
    this.subject = '',
    this.className = '',
    this.remarkBy,
  });

  @override
  List<Object?> get props => [
    id,
    teacherId,
    name,
    sex,
    date,
    courseId,
    timeSlotId,
    subject,
    className,
    remark,
    remarkBy,
    text,
    at,
  ];
}

enum ReminderResult {
  sent('SENT'),
  alreadyToday('ALREADY_TODAY'),
  nothingMissing('NOTHING_MISSING');

  const ReminderResult(this.wire);
  final String wire;
}
