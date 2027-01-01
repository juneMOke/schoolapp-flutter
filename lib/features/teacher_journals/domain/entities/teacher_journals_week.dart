import 'package:equatable/equatable.dart';

/// L'état d'une journée, jugé par le serveur. Celle d'aujourd'hui est en
/// cours, jamais en retard ; un jour de congé ou d'examen n'attend rien.
enum JournalDayState {
  none('NONE'),
  upcoming('UPCOMING'),
  today('TODAY'),
  incomplete('INCOMPLETE'),
  complete('COMPLETE'),
  visaed('VISED');

  const JournalDayState(this.wire);
  final String wire;

  static JournalDayState? fromWire(String? wire) =>
      values.where((s) => s.wire == wire).firstOrNull;
}

/// Un visa ou une relance : qui, et quand.
class JournalGesture extends Equatable {
  final String? by;
  final DateTime at;

  const JournalGesture({required this.by, required this.at});

  @override
  List<Object?> get props => [by, at];
}

class TeacherJournalDay extends Equatable {
  final DateTime date;
  final JournalDayState state;
  final int expected;
  final int filled;
  final JournalGesture? visa;

  /// Une séance est arrivée, ou a changé, après le visa.
  final bool changedSinceVisa;

  const TeacherJournalDay({
    required this.date,
    required this.state,
    this.expected = 0,
    this.filled = 0,
    this.visa,
    this.changedSinceVisa = false,
  });

  @override
  List<Object?> get props => [
    date,
    state,
    expected,
    filled,
    visa,
    changedSinceVisa,
  ];
}

/// Une séance passée que l'enseignant n'a pas remplie.
class MissingSession extends Equatable {
  final String courseId;
  final DateTime date;
  final String timeSlotId;

  /// « HH:mm » ; nul si le créneau n'existe plus.
  final String? start;
  final String subject;
  final String className;

  const MissingSession({
    required this.courseId,
    required this.date,
    required this.timeSlotId,
    required this.start,
    required this.subject,
    required this.className,
  });

  @override
  List<Object?> get props => [
    courseId,
    date,
    timeSlotId,
    start,
    subject,
    className,
  ];
}

class TeacherJournal extends Equatable {
  final String teacherId;
  final String name;

  /// M ou F ; nul s'il n'est pas connu.
  final String? sex;
  final List<String> subjects;
  final int courses;
  final int lateCourses;
  final int filled;
  final int due;
  final List<TeacherJournalDay> days;
  final List<MissingSession> missing;

  /// La dernière relance pour cette semaine.
  final JournalGesture? reminder;

  /// Une relance par jour : le bouton attend demain.
  final bool remindedToday;

  const TeacherJournal({
    required this.teacherId,
    required this.name,
    this.sex,
    this.subjects = const [],
    this.courses = 0,
    this.lateCourses = 0,
    this.filled = 0,
    this.due = 0,
    this.days = const [],
    this.missing = const [],
    this.reminder,
    this.remindedToday = false,
  });

  List<TeacherJournalDay> get toSign => [
    for (final day in days)
      if (day.state == JournalDayState.complete) day,
  ];

  @override
  List<Object?> get props => [
    teacherId,
    name,
    sex,
    subjects,
    courses,
    lateCourses,
    filled,
    due,
    days,
    missing,
    reminder,
    remindedToday,
  ];
}

/// La semaine de tous les enseignants. Les totaux viennent du serveur : rien
/// ne se recompte ici.
class TeacherJournalsWeek extends Equatable {
  final DateTime today;
  final DateTime monday;
  final int teacherCount;
  final int toRemind;
  final int toSign;
  final int filled;
  final int due;

  /// Les réponses non lues, toutes semaines confondues.
  final int unreadReplies;
  final List<TeacherJournal> teachers;

  const TeacherJournalsWeek({
    required this.today,
    required this.monday,
    this.teacherCount = 0,
    this.toRemind = 0,
    this.toSign = 0,
    this.filled = 0,
    this.due = 0,
    this.unreadReplies = 0,
    this.teachers = const [],
  });

  @override
  List<Object?> get props => [
    today,
    monday,
    teacherCount,
    toRemind,
    toSign,
    filled,
    due,
    unreadReplies,
    teachers,
  ];
}
