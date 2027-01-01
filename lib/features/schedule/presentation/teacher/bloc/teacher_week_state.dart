import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/teacher/teacher_class.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/teacher_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';

enum TeacherWeekStatus { loading, ready, failure }

const _keep = Object();

class TeacherWeekState extends Equatable {
  final TeacherWeekStatus status;
  final Failure? failure;

  /// Aujourd'hui, à l'heure de l'école.
  final DateTime today;
  final WeeklyTimetable? timetable;
  final List<TeacherClass> classes;
  final Map<String, ClassCalendarWeek> calendars;
  final LessonsReturn? lessons;

  /// Les choix de l'utilisateur ; `null` : la valeur par défaut de l'écran.
  final ScheduleViewMode? mode;
  final Weekday? day;
  final DateTime? week;

  /// La « Vue professeur » (direction) ; `null` : le compte connecté.
  final String? teacherId;

  /// [teacherId] vient de la mémoire de l'appareil, pas d'un geste.
  final bool remembered;
  final List<TimetableTeacher> teachers;

  const TeacherWeekState({
    required this.today,
    this.status = TeacherWeekStatus.loading,
    this.failure,
    this.timetable,
    this.classes = const [],
    this.calendars = const {},
    this.lessons,
    this.mode,
    this.day,
    this.week,
    this.teacherId,
    this.remembered = false,
    this.teachers = const [],
  });

  DateTime get thisWeek => CalendarDays.mondayOf(today);

  /// La semaine qui s'ouvre d'elle-même : celle où les cours ont lieu.
  DateTime get defaultWeek => lessons?.week ?? thisWeek;

  DateTime get monday => week ?? defaultWeek;

  bool get isThisWeek => monday == thisWeek;

  TimetableTeacher? get teacher =>
      teachers.where((t) => t.id == teacherId).firstOrNull;

  /// `null` tant que rien n'est lu.
  TeacherWeek? get shown => switch (timetable) {
    null => null,
    final t => TeacherWeek(timetable: t, monday: monday, calendars: calendars),
  };

  /// Le jour courant de la semaine montrée ; `null` ailleurs et le dimanche.
  Weekday? get todayWeekday => !isThisWeek || today.weekday == DateTime.sunday
      ? null
      : Weekday.values[today.weekday - DateTime.monday];

  /// Le jour ouvert en vue Jour : le choix, sinon aujourd'hui, sinon le
  /// prochain jour de cours de la semaine, sinon son premier jour de cours.
  Weekday get selectedDay {
    if (day ?? todayWeekday case final chosen?) return chosen;
    final next = lessons?.nextDay;
    if (next != null && CalendarDays.mondayOf(next) == monday) {
      return Weekday.values[next.weekday - DateTime.monday];
    }
    final week = shown;
    return Weekday.values
            .where(
              (d) =>
                  week != null &&
                  week.sessionsOn(d).isNotEmpty &&
                  !week.isClosed(d),
            )
            .firstOrNull ??
        Weekday.mon;
  }

  TeacherWeekState copyWith({
    TeacherWeekStatus? status,
    Object? failure = _keep,
    DateTime? today,
    Object? timetable = _keep,
    List<TeacherClass>? classes,
    Map<String, ClassCalendarWeek>? calendars,
    Object? lessons = _keep,
    Object? mode = _keep,
    Object? day = _keep,
    Object? week = _keep,
    Object? teacherId = _keep,
    bool? remembered,
    List<TimetableTeacher>? teachers,
  }) => TeacherWeekState(
    status: status ?? this.status,
    failure: failure == _keep ? this.failure : failure as Failure?,
    today: today ?? this.today,
    timetable: timetable == _keep
        ? this.timetable
        : timetable as WeeklyTimetable?,
    classes: classes ?? this.classes,
    calendars: calendars ?? this.calendars,
    lessons: lessons == _keep ? this.lessons : lessons as LessonsReturn?,
    mode: mode == _keep ? this.mode : mode as ScheduleViewMode?,
    day: day == _keep ? this.day : day as Weekday?,
    week: week == _keep ? this.week : week as DateTime?,
    teacherId: teacherId == _keep ? this.teacherId : teacherId as String?,
    remembered: remembered ?? this.remembered,
    teachers: teachers ?? this.teachers,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    today,
    timetable,
    classes,
    calendars,
    lessons,
    mode,
    day,
    week,
    teacherId,
    remembered,
    teachers,
  ];
}
