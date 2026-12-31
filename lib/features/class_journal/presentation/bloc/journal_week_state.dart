import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_week.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';

enum JournalWeekStatus { loading, ready, failure }

/// Séances : les gestes. Cahier : les neuf colonnes officielles, à lire.
enum JournalViewMode { seances, cahier }

/// Comment la fenêtre d'une séance s'ouvre.
enum JournalWindowMode { read, write }

/// Mon journal : une semaine, le jour choisi, et la séance ouverte.
class JournalWeekState extends Equatable {
  final JournalWeekStatus status;
  final Failure? failure;

  /// L'heure murale de l'école.
  final DateTime now;

  /// Le jour affiché (minuit, heure locale), du lundi au samedi.
  final DateTime selected;
  final JournalWeek? week;

  /// Les fériés et congés, par jour ; un jour absent a cours.
  final Map<DateTime, List<CalendarElement>> closed;
  final JournalViewMode mode;

  /// La séance ouverte dans la fenêtre : l'identifiant de son entrée.
  final String? seanceId;
  final JournalWindowMode window;
  final bool saving;
  final bool saveFailed;

  /// La dernière séance remplie d'un geste, et combien de fois : la ligne
  /// s'éclaire à chaque remplissage.
  final (String, int)? filled;

  const JournalWeekState({
    this.status = JournalWeekStatus.loading,
    this.failure,
    required this.now,
    required this.selected,
    this.week,
    this.closed = const {},
    this.mode = JournalViewMode.seances,
    this.seanceId,
    this.window = JournalWindowMode.read,
    this.saving = false,
    this.saveFailed = false,
    this.filled,
  });

  static const _keep = Object();

  JournalWeekState copyWith({
    JournalWeekStatus? status,
    Object? failure = _keep,
    DateTime? now,
    DateTime? selected,
    Object? week = _keep,
    Map<DateTime, List<CalendarElement>>? closed,
    JournalViewMode? mode,
    Object? seanceId = _keep,
    JournalWindowMode? window,
    bool? saving,
    bool? saveFailed,
    (String, int)? filled,
  }) => JournalWeekState(
    status: status ?? this.status,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    now: now ?? this.now,
    selected: selected ?? this.selected,
    week: identical(week, _keep) ? this.week : week as JournalWeek?,
    closed: closed ?? this.closed,
    mode: mode ?? this.mode,
    seanceId: identical(seanceId, _keep) ? this.seanceId : seanceId as String?,
    window: window ?? this.window,
    saving: saving ?? this.saving,
    saveFailed: saveFailed ?? this.saveFailed,
    filled: filled ?? this.filled,
  );

  DateTime get today => DateTime(now.year, now.month, now.day);
  DateTime get home => homeOf(today);

  /// Le dimanche, le journal s'ouvre sur le lundi qui vient.
  static DateTime homeOf(DateTime today) => today.weekday == DateTime.sunday
      ? DateTime(today.year, today.month, today.day + 1)
      : today;

  static DateTime mondayOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

  DateTime get monday => mondayOf(selected);

  /// Combien de semaines séparent celle-ci de la semaine affichée.
  int get weeksAway =>
      (monday.difference(mondayOf(home)).inHours / (24 * 7)).round();

  JournalDay? get day => week?.dayOf(selected);

  List<CalendarElement> closedOn(DateTime day) => closed[day] ?? const [];

  JournalLine? get seance => lineOf(seanceId);

  JournalLine? lineOf(String? id) => id == null
      ? null
      : day?.lines.where((l) => l.idOn(selected) == id).firstOrNull;

  /// La séance à mettre en avant : celle qui se tient, sinon la première à
  /// remplir. Un jour à venir n'en a pas.
  JournalLine? get focus {
    final lines = day?.lines ?? const [];
    return lines
        .where((l) => !l.isFilled && l.isDue(selected, now))
        .firstOrNull;
  }

  /// Une séance écrite n'est pas encore partie.
  bool get hasPending =>
      week?.days.any(
        (d) =>
            d.lines.any((l) => l.entry?.syncState == RecordSyncState.pending),
      ) ??
      false;

  @override
  List<Object?> get props => [
    status,
    failure,
    now,
    selected,
    week,
    closed,
    mode,
    seanceId,
    window,
    saving,
    saveFailed,
    filled,
  ];
}
