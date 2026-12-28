import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

export 'class_timetable_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_class_memory.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_printer.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_resources.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/dated_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/draft_editing.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/flush_follower.dart';
import 'package:school_app_flutter/core/offline/pull_failure.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/timetable_printing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';

/// Agenda & Horaires ▸ Emploi du temps : la consultation par classe, lue en
/// local (A17 : les versions publiées de toutes les classes descendent sous
/// `schedule.read`).
class ClassTimetableCubit extends Cubit<ClassTimetableState>
    with DatedWeekCubit, FlushFollower, TimetablePrinting, DraftEditing {
  @override
  final ClassTimetableReader reader;
  @override
  final ClassCalendarReader? calendarReader;
  @override
  final TimetableEditor? editor;
  @override
  final TimetablePrinter? printer;
  @override
  final PullCoordinator? coordinator;
  final TimetableClassMemory? _memory;

  /// La classe que la mémoire de l'appareil retient déjà.
  String? _kept;

  /// La mémoire n'ouvre une classe qu'à la première lecture : ensuite,
  /// « aucune classe » est un choix (un cycle sans classe).
  bool _opened = false;

  /// Le jour des dernières données lues.
  DateTime? _dayRead;
  Future<void> _reading = Future.value();

  @override
  final DateTime Function() schoolToday;

  ClassTimetableCubit(
    this.reader, {
    this.calendarReader,
    this.editor,
    this.printer,
    this.coordinator,
    TimetableClassMemory? memory,
    SyncEngine? engine,
    DateTime Function()? schoolToday,
  }) : _memory = memory,
       schoolToday = schoolToday ?? DateTime.now,
       super(const ClassTimetableState()) {
    followFlushes(engine);
  }

  Future<void> load({bool pull = false}) async {
    try {
      final coordinator = pull ? this.coordinator : null;
      final report = await coordinator?.pullSubset(kClassTimetableResources);
      if (report != null && !report.offline) {
        await coordinator?.pullSubset(kClassTimetableCalendarResources);
      }
      var options = await reader.classOptions();
      PullRunReport? classes;
      if (options.isEmpty && report != null && !report.offline) {
        classes = await coordinator?.pullSubset(kClassTimetableClassResources);
        options = await reader.classOptions();
      }
      final cycles = await reader.cycles();
      final remembered = _opened ? null : await _memory?.read();
      // Rien n'est jamais descendu : une classe sans séance ne veut rien dire,
      // l'échec du tirage se montre.
      final unknown = options.isEmpty || !await reader.everPulled();
      if (isClosed) return;
      final failure = unknown
          ? pullFailure(report) ?? pullFailure(classes)
          : null;
      if (failure != null) {
        emit(
          state.copyWith(
            status: ClassTimetableStatus.failure,
            failure: failure,
          ),
        );
        return;
      }
      final restore =
          !_opened &&
          state.classroomId == null &&
          options.any((o) => o.classroomId == remembered);
      _opened = true;
      if (restore) _kept = remembered;
      emit(
        state.copyWith(
          status: ClassTimetableStatus.ready,
          options: options,
          cycles: cycles,
          classroomId: restore ? remembered : null,
          remembered: restore ? true : null,
        ),
      );
      await reloadView();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ClassTimetableStatus.failure,
          failure: StorageFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> selectClass(String? classroomId) async {
    if (classroomId == state.classroomId) return;
    clearUndo();
    emit(
      state.copyWith(
        classroomId: classroomId,
        remembered: false,
        undoDepth: 0,
        clearResumption: true,
        clearClassroom: classroomId == null,
        clearView: true,
        clearCalendar: true,
      ),
    );
    await reloadView();
  }

  void setMode(ClassTimetableMode? mode) => emit(
    mode == null ? state.copyWith(clearMode: true) : state.copyWith(mode: mode),
  );

  void setDay(Weekday? day) => emit(
    day == null ? state.copyWith(clearDay: true) : state.copyWith(day: day),
  );

  /// L'écran resté ouvert d'un jour à l'autre : ce qui se dit d'« aujourd'hui »
  /// et de la reprise se relit.
  Future<void> followDay() async {
    final read = _dayRead;
    if (read != null && read != _today) await reloadView();
  }

  DateTime get _today {
    final day = schoolToday();
    return DateTime.utc(day.year, day.month, day.day);
  }

  @override
  Future<void> refresh() async {
    if (isClosed) return;
    try {
      final options = await reader.classOptions();
      if (isClosed) return;
      emit(state.copyWith(options: options));
    } catch (_) {
      // La lecture de la classe, juste après, dira la panne.
    }
    await reloadView();
  }

  /// Une lecture à la fois : la dernière demandée est la dernière montrée.
  @override
  Future<void> reloadView() => _reading = _reading.then((_) => _readView());

  Future<void> _readView() async {
    final selected = state.selected;
    if (selected == null) {
      // Une classe inconnue dans l'adresse (fermée, d'une autre école, lien
      // périmé) : l'adresse se corrige, le sélecteur reste ouvert.
      if (state.classroomId != null &&
          state.status == ClassTimetableStatus.ready &&
          !isClosed) {
        emit(state.copyWith(clearClassroom: true, clearView: true));
      }
      return;
    }
    try {
      final view = await reader.load(selected);
      final today = _today;
      final lessons = await resumptionOf(view);
      final monday = state.week ?? lessons?.week ?? thisWeek;
      final calendar = await calendarOf(selected, monday);
      final current = monday == thisWeek
          ? calendar
          : await calendarOf(selected, thisWeek);
      if (isClosed || state.classroomId != selected.classroomId) return;
      _dayRead = today;
      followDraft(view);
      // D'un seul tenant : la grille ne passe pas par une semaine de trop.
      emit(
        state
            .copyWith(clearResumption: true)
            .copyWith(
              view: view,
              resumption: lessons?.week,
              nextLessonDay: lessons?.nextDay,
              currentWeek: current,
              calendar: calendar,
              clearCalendar: calendar == null,
              undoDepth: undoDepth,
            ),
      );
      _keep(selected.classroomId);
      if (shownWeek != monday) await reloadCalendar();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ClassTimetableStatus.failure,
          failure: StorageFailure(e.toString()),
        ),
      );
    }
  }

  /// Seule une classe qui s'est ouverte se retient : un lien périmé n'efface
  /// pas la dernière.
  void _keep(String classroomId) {
    if (classroomId == _kept) return;
    _kept = classroomId;
    unawaited(_memory?.write(classroomId));
  }
}
