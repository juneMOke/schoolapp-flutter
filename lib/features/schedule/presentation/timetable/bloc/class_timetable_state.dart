import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';

enum ClassTimetableStatus { loading, ready, failure }

/// Semaine ou Jour (EDT-R12) ; `null` : la vue par défaut selon la largeur.
enum ClassTimetableMode { week, day }

class ClassTimetableState extends Equatable {
  final ClassTimetableStatus status;
  final Failure? failure;
  final List<TimetableClassOption> options;
  final List<TimetableCycle> cycles;
  final String? classroomId;

  /// La classe vient de la mémoire de l'appareil, pas d'un geste : l'adresse
  /// se corrige sans entrée d'historique.
  final bool remembered;
  final ClassTimetableView? view;
  final ClassTimetableMode? mode;
  final Weekday? day;

  /// Le lundi de la semaine choisie (R17) ; `null` : la semaine par défaut,
  /// celle de la reprise des cours (F6).
  final DateTime? week;

  /// La semaine où les cours de la classe reprennent ; `null` : inconnue, la
  /// semaine en cours en tient lieu.
  final DateTime? resumption;

  /// Le prochain jour de cours après aujourd'hui, et la semaine en cours du
  /// calendrier : la tuile « Aujourd'hui », quelle que soit la semaine montrée.
  final DateTime? nextLessonDay;
  final ClassCalendarWeek? currentWeek;

  /// Ce que le calendrier publié dit de cette semaine, pour cette classe.
  final ClassCalendarWeek? calendar;

  /// Un geste est en cours (commencer, copier, abandonner, publier) : ses
  /// boutons attendent, un second appui ne le relance pas (I19).
  final bool busy;

  /// Combien de gestes « Annuler » peut défaire.
  final int undoDepth;

  const ClassTimetableState({
    this.status = ClassTimetableStatus.loading,
    this.failure,
    this.options = const [],
    this.cycles = const [],
    this.classroomId,
    this.remembered = false,
    this.view,
    this.mode,
    this.day,
    this.week,
    this.resumption,
    this.nextLessonDay,
    this.currentWeek,
    this.calendar,
    this.busy = false,
    this.undoDepth = 0,
  });

  TimetableClassOption? get selected {
    for (final o in options) {
      if (o.classroomId == classroomId) return o;
    }
    return null;
  }

  ClassTimetableState copyWith({
    ClassTimetableStatus? status,
    Failure? failure,
    List<TimetableClassOption>? options,
    List<TimetableCycle>? cycles,
    String? classroomId,
    bool? remembered,
    bool clearClassroom = false,
    ClassTimetableView? view,
    bool clearView = false,
    ClassTimetableMode? mode,
    bool clearMode = false,
    Weekday? day,
    bool clearDay = false,
    DateTime? week,
    bool clearWeek = false,
    DateTime? resumption,
    DateTime? nextLessonDay,
    ClassCalendarWeek? currentWeek,
    bool clearResumption = false,
    ClassCalendarWeek? calendar,
    bool clearCalendar = false,
    bool? busy,
    int? undoDepth,
  }) => ClassTimetableState(
    status: status ?? this.status,
    failure: failure,
    options: options ?? this.options,
    cycles: cycles ?? this.cycles,
    classroomId: clearClassroom ? null : (classroomId ?? this.classroomId),
    remembered: remembered ?? this.remembered,
    view: clearView ? null : (view ?? this.view),
    mode: clearMode ? null : (mode ?? this.mode),
    day: clearDay ? null : (day ?? this.day),
    week: clearWeek ? null : (week ?? this.week),
    resumption: clearResumption ? null : (resumption ?? this.resumption),
    nextLessonDay: clearResumption
        ? null
        : (nextLessonDay ?? this.nextLessonDay),
    currentWeek: clearResumption ? null : (currentWeek ?? this.currentWeek),
    calendar: clearCalendar ? null : (calendar ?? this.calendar),
    busy: busy ?? this.busy,
    undoDepth: undoDepth ?? this.undoDepth,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    options,
    cycles,
    classroomId,
    remembered,
    view,
    mode,
    day,
    week,
    resumption,
    nextLessonDay,
    currentWeek,
    calendar,
    busy,
    undoDepth,
  ];
}
