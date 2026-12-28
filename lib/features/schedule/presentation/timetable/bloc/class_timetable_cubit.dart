import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'class_timetable_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_class_memory.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_undo.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_inverse.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_printer.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_resources.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/dated_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/ended_gestures.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/pull_failure.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/timetable_printing.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_copy_plan.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';

/// Agenda & Horaires ▸ Emploi du temps : la consultation par classe, lue en
/// local (A17 : les versions publiées de toutes les classes descendent sous
/// `schedule.read`).
class ClassTimetableCubit extends Cubit<ClassTimetableState>
    with DatedWeekCubit, TimetablePrinting, EndedGestures {
  @override
  final ClassTimetableReader reader;
  @override
  final ClassCalendarReader? calendarReader;
  final TimetableEditor? _editor;
  @override
  final TimetablePrinter? printer;
  @override
  final PullCoordinator? coordinator;
  final TimetableClassMemory? _memory;
  final _undo = TimetableUndo<CellChange>();
  @override
  final DateTime Function() schoolToday;

  ClassTimetableCubit(
    this.reader, {
    this.calendarReader,
    TimetableEditor? editor,
    this.printer,
    this.coordinator,
    TimetableClassMemory? memory,
    DateTime Function()? schoolToday,
  }) : _editor = editor,
       _memory = memory,
       schoolToday = schoolToday ?? DateTime.now,
       super(const ClassTimetableState());

  Future<void> load({bool pull = false}) async {
    try {
      final coordinator = pull ? this.coordinator : null;
      final report = await coordinator?.pullSubset(kClassTimetableResources);
      final options = await reader.classOptions();
      final cycles = await reader.cycles();
      final remembered = await _memory?.read();
      if (isClosed) return;
      final failure = options.isEmpty ? pullFailure(report) : null;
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
          state.classroomId == null &&
          options.any((o) => o.classroomId == remembered);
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
    _undo.clear();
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
    if (classroomId != null) unawaited(_memory?.write(classroomId));
    await reloadView();
  }

  void setMode(ClassTimetableMode? mode) => emit(
    mode == null ? state.copyWith(clearMode: true) : state.copyWith(mode: mode),
  );

  void setDay(Weekday? day) => emit(
    day == null ? state.copyWith(clearDay: true) : state.copyWith(day: day),
  );

  // ── Brouillon (sous `schedule.write`) ──

  @override
  Future<Either<Failure, Unit>> startDraft() {
    _undo.clear();
    return _edit((editor, view) => editor.start(view));
  }

  /// Poser, changer, libérer, échanger : un geste, un pas d'« Annuler ».
  @override
  Future<Either<Failure, Unit>> setCells(List<CellChange> changes) => _edit((
    editor,
    view,
  ) async {
    final inverse = inverseOf(view, changes);
    final result = await editor.setCells(view, changes);
    // La classe a pu changer pendant l'écriture : le pas n'est plus le sien.
    if (result.isRight() && state.classroomId == view.classroom.classroomId) {
      _undo.push(inverse);
    }
    return result;
  });

  /// « Annuler » (F5) : le dernier geste est défait par un geste ordinaire,
  /// envoyé comme les autres. Un échec le laisse à refaire.
  Future<Either<Failure, Unit>> undo() => _edit((editor, view) async {
    final step = _undo.pop();
    if (step == null) return const Left(StorageFailure());
    final result = await editor.setCells(view, step);
    if (result.isLeft() && state.classroomId == view.classroom.classroomId) {
      _undo.push(step);
    }
    return result;
  });

  /// Les classes de même grille dont on peut copier l'emploi du temps.
  Future<List<CopySource>> copySources() async {
    final view = state.view;
    return view == null ? const [] : reader.copySources(view);
  }

  /// Copier (I15) : le brouillon est remplacé par la copie, case par case ;
  /// sans brouillon, il commence d'abord.
  Future<Either<Failure, Unit>> copyFrom(CopySource source) async {
    if (!(state.view?.hasDraft ?? false)) {
      final started = await startDraft();
      if (started.isLeft()) return started;
    }
    final view = state.view;
    if (view == null) return const Left(StorageFailure());
    return setCells(TimetableCopyPlan.of(view, source).changes);
  }

  Future<Either<Failure, Unit>> abandonDraft() => _edit((editor, view) async {
    final result = await editor.abandon(view);
    if (result.isRight()) _undo.clear();
    return result;
  });

  /// En ligne, avec la révision lue ; après, ou sur TIMETABLE_DRAFT_CHANGED,
  /// les flux sont re-tirés (la tentative suivante a la bonne révision).
  Future<Either<Failure, Unit>> publish() async {
    final result = await _edit((editor, view) => editor.publish(view));
    if (result.isRight()) _undo.clear();
    final coordinator = this.coordinator;
    final changed = result.fold(
      (f) =>
          f is TimetableRefusalFailure && f.code == 'TIMETABLE_DRAFT_CHANGED',
      (_) => true,
    );
    if (changed && coordinator != null && !isClosed) {
      try {
        await coordinator.pullSubset(kClassTimetableResources);
      } catch (_) {
        // Le tirage suivant rattrapera ; la version locale reste lisible.
      }
      await reloadView();
    }
    return result;
  }

  Future<Either<Failure, Unit>> _edit(
    Future<Either<Failure, Unit>> Function(TimetableEditor, ClassTimetableView)
    gesture,
  ) async {
    final editor = _editor;
    final view = state.view;
    if (editor == null || view == null || state.busy) {
      return const Left(StorageFailure());
    }
    emit(state.copyWith(busy: true));
    try {
      final result = await gesture(editor, view);
      // Le point d'état des classes suit le brouillon ouvert ou clos.
      final options = await reader.classOptions();
      if (isClosed) return result;
      emit(state.copyWith(options: options));
      await reloadView();
      return result;
    } finally {
      if (!isClosed) {
        emit(state.copyWith(busy: false, undoDepth: _undo.length));
      }
    }
  }

  @override
  Future<void> reloadView() async {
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
      final lessons = await resumptionOf(view);
      final monday = state.week ?? lessons?.week ?? thisWeek;
      final calendar = await calendarOf(selected, monday);
      final current = monday == thisWeek
          ? calendar
          : await calendarOf(selected, thisWeek);
      if (isClosed || state.classroomId != selected.classroomId) return;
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
            ),
      );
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
}
