import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_failure.dart';
import 'package:school_app_flutter/core/offline/pull_run_report.dart';
import 'package:school_app_flutter/features/schedule/data/repositories/offline/schedule_pull_repository_impl.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_view_memory.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_pull_handlers.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';

export 'teacher_week_state.dart';

typedef MyTimetable =
    Future<Either<Failure, WeeklyTimetable>> Function(String academicYearId);

/// Cours ▸ Emploi du temps : la semaine du professeur, lue sur la tablette et
/// posée sur le calendrier ; pour la direction, celle d'un autre professeur.
class TeacherWeekCubit extends Cubit<TeacherWeekState> {
  final MyTimetable _mine;
  final TeacherTimetableReader _reader;
  final Future<PullRunReport?> Function({required bool direction}) _pull;
  final TeacherViewMemory? _memory;
  final DateTime Function() _schoolToday;
  StreamSubscription<Set<String>>? _pulls;

  String? _yearId;
  bool _direction = false;

  /// Le numéro de la dernière lecture demandée : elle seule s'affiche, quel que
  /// soit l'ordre d'arrivée.
  int _seq = 0;

  TeacherWeekCubit({
    required MyTimetable mine,
    required TeacherTimetableReader reader,
    required Future<PullRunReport?> Function({required bool direction}) pull,
    required DateTime Function() schoolToday,
    TeacherViewMemory? memory,
    Stream<Set<String>>? pulls,
    Set<String> watched = const {},
  }) : _mine = mine,
       _reader = reader,
       _pull = pull,
       _memory = memory,
       _schoolToday = schoolToday,
       super(TeacherWeekState(today: CalendarDays.of(schoolToday()))) {
    _pulls = pulls?.listen((resources) {
      if (resources.intersection(watched).isNotEmpty) unawaited(_read());
    }, onError: (_) {});
  }

  /// Une fois l'année connue. [direction] : le compte peut lire l'emploi du
  /// temps des autres professeurs.
  Future<void> start(String academicYearId, {required bool direction}) async {
    _yearId = academicYearId;
    _direction = direction;
    if (direction && state.teacherId == null) {
      final remembered = await _memory?.read();
      if (isClosed) return;
      if (remembered != null && state.teacherId == null) {
        emit(state.copyWith(teacherId: remembered, remembered: true));
      }
    }
    await _load();
  }

  /// F5 et « Réessayer » : le squelette ne revient que s'il n'y a rien à
  /// montrer.
  Future<void> reload() async {
    if (_yearId == null) return;
    if (state.status == TeacherWeekStatus.failure) {
      emit(state.copyWith(status: TeacherWeekStatus.loading, failure: null));
    }
    await _load();
  }

  Future<void> _load() async {
    // Le local d'abord ; vide, il ne veut rien dire avant la fin du tirage.
    await _read(settled: false);
    final report = await _pullSafely();
    if (isClosed) return;
    // Un flux voisin refusé (le calendrier) n'explique pas une semaine vide.
    await _read(
      failure: pullFailure(
        report,
        resource: state.teacher == null
            ? kScheduleSessionsResource
            : kScheduleTimetableCellsResource,
      ),
    );
  }

  Future<PullRunReport?> _pullSafely() async {
    try {
      return await _pull(direction: _direction);
    } catch (_) {
      return null;
    }
  }

  /// [failure] : la panne du tirage, montrée seulement s'il n'y a rien d'autre.
  Future<void> _read({bool settled = true, Failure? failure}) async {
    final yearId = _yearId;
    if (yearId == null) return;
    final seq = ++_seq;
    final result = await _timetable(yearId);
    if (isClosed || seq != _seq) return;
    await result.fold(
      (error) async {
        if (!settled || state.status == TeacherWeekStatus.ready) return;
        emit(state.copyWith(status: TeacherWeekStatus.failure, failure: error));
      },
      (timetable) async {
        final empty = _isEmpty(timetable);
        if (empty && !settled) return;
        if (empty && failure != null) {
          emit(
            state.copyWith(status: TeacherWeekStatus.failure, failure: failure),
          );
          return;
        }
        await _show(timetable, seq);
      },
    );
  }

  static bool _isEmpty(WeeklyTimetable t) =>
      t.rows.every((r) => r.cells.values.every((c) => c == null));

  Future<Either<Failure, WeeklyTimetable>> _timetable(String yearId) async {
    try {
      if (_direction) {
        final teachers = await _reader.teachers();
        if (isClosed) return const Left(StorageFailure());
        emit(state.copyWith(teachers: teachers));
        final id = state.teacher?.id;
        if (id != null) {
          return Right(await _reader.timetableOf(id, academicYearId: yearId));
        }
      }
      return (await _mine(yearId)).map(
        // Les six jours, même sans séance : la semaine est datée.
        (t) => WeeklyTimetable(
          academicYearId: t.academicYearId,
          teacherId: t.teacherId,
          classroomId: t.classroomId,
          days: Weekday.values,
          rows: t.rows,
        ),
      );
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  Future<void> _show(WeeklyTimetable timetable, int seq) async {
    final today = CalendarDays.of(_schoolToday());
    final lessonDays = <String, Set<Weekday>>{};
    for (final row in timetable.rows) {
      row.cells.forEach((day, cell) {
        if (cell != null) (lessonDays[cell.classroomId] ??= {}).add(day);
      });
    }
    // Le calendrier et les effectifs enrichissent : sans eux, la semaine reste
    // juste.
    var next = state.copyWith(
      status: TeacherWeekStatus.ready,
      failure: null,
      today: today,
      timetable: timetable,
    );
    try {
      final classes = await _reader.classes(
        lessonDays.keys.toSet(),
        mine: state.teacher == null,
      );
      next = next.copyWith(
        classes: classes,
        lessons: await _reader.resumption(
          classes,
          today: today,
          lessonDays: lessonDays,
        ),
      );
      // La semaine choisie entre-temps prime sur celle lue au départ.
      next = next.copyWith(week: state.week);
      next = next.copyWith(
        calendars: await _reader.calendars(classes, next.monday),
      );
    } catch (_) {}
    if (isClosed || seq != _seq) return;
    emit(
      next.copyWith(
        mode: state.mode,
        day: state.day,
        week: state.week,
        teacherId: state.teacherId,
      ),
    );
    if (state.monday != next.monday) await _readCalendars();
  }

  void setMode(ScheduleViewMode? mode) => emit(state.copyWith(mode: mode));

  void setDay(Weekday? day) => emit(state.copyWith(day: day));

  Future<void> shiftWeek(int delta) =>
      setWeek(CalendarDays.addDays(state.monday, 7 * delta));

  /// « Aujourd'hui » : la semaine en cours et son jour, même en congé.
  Future<void> goToday() async {
    setDay(null);
    await setWeek(state.thisWeek);
  }

  /// Va à [day] : sa semaine, et lui-même en vue Jour.
  Future<void> openDay(DateTime day) async {
    setDay(Weekday.values[day.weekday - DateTime.monday]);
    await setWeek(day);
  }

  /// `null` : la semaine par défaut.
  Future<void> setWeek(DateTime? day) async {
    final monday = day == null ? null : CalendarDays.mondayOf(day);
    final ready = state.status == TeacherWeekStatus.ready;
    final week = ready && monday == state.defaultWeek ? null : monday;
    if (week == state.week) return;
    emit(state.copyWith(week: week));
    if (ready) await _readCalendars();
  }

  Future<void> _readCalendars() async {
    final monday = state.monday;
    try {
      final calendars = await _reader.calendars(state.classes, monday);
      // Deux semaines feuilletées vite : seule la dernière compte.
      if (isClosed || state.monday != monday) return;
      emit(state.copyWith(calendars: calendars));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(calendars: const {}));
    }
  }

  Future<void> selectTeacher(String? teacherId) async {
    if (teacherId == state.teacherId) return;
    emit(
      TeacherWeekState(
        today: state.today,
        mode: state.mode,
        day: state.day,
        week: state.week,
        teachers: state.teachers,
        teacherId: teacherId,
      ),
    );
    unawaited(_memory?.write(teacherId));
    await _read();
  }

  /// L'écran resté ouvert d'un jour à l'autre.
  Future<void> followDay() async {
    if (_yearId == null || state.today == CalendarDays.of(_schoolToday())) {
      return;
    }
    await _read();
  }

  @override
  Future<void> close() async {
    await _pulls?.cancel();
    return super.close();
  }
}
