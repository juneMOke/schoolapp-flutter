import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_undo.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_resources.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/flush_follower.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_inverse.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_copy_plan.dart';

/// Les gestes du brouillon, sous `schedule.write` : commencer, poser, défaire,
/// copier, reprendre, abandonner, publier. Un geste à plusieurs temps ne vaut
/// que pour la classe où il a commencé : si l'on en change entre deux, la suite
/// n'écrit rien.
mixin DraftEditing on Cubit<ClassTimetableState>, FlushFollower {
  ClassTimetableReader get reader;
  TimetableEditor? get editor;
  PullCoordinator? get coordinator;

  final _undo = TimetableUndo<CellChange>();

  /// Le brouillon que les pas de [_undo] défont.
  String? _undoDraft;

  int get undoDepth => _undo.length;

  void clearUndo() {
    _undo.clear();
    _undoDraft = null;
  }

  /// Les pas d'un brouillon clos ne défont rien dans celui qui l'a remplacé. Un
  /// brouillon commencé ici garde les siens quand le serveur lui donne son id.
  void followDraft(ClassTimetableView view) {
    final draft = view.header?.draftId;
    if (_undoDraft == null || draft == _undoDraft) return;
    final before = state.view?.header;
    final renamed =
        draft != null &&
        before?.draftId == _undoDraft &&
        (before?.isStarting ?? false) &&
        view.header?.pendingGesture == null;
    if (renamed) {
      _undoDraft = draft;
    } else {
      clearUndo();
    }
  }

  /// Le brouillon de [classroomId] est-il à l'écran ?
  bool _drafting(String classroomId) {
    final view = state.view;
    return view != null &&
        view.classroom.classroomId == classroomId &&
        view.hasDraft;
  }

  Future<Either<Failure, Unit>> startDraft() {
    clearUndo();
    return _edit((editor, view) => editor.start(view));
  }

  /// Poser, changer, libérer, échanger : un geste, un pas d'« Annuler ».
  Future<Either<Failure, Unit>> setCells(List<CellChange> changes) => _edit((
    editor,
    view,
  ) async {
    final inverse = inverseOf(view, changes);
    final result = await editor.setCells(view, changes);
    // La classe a pu changer pendant l'écriture : le pas n'est plus le sien.
    if (result.isRight() && state.classroomId == view.classroom.classroomId) {
      _undo.push(inverse);
      _undoDraft = view.header?.draftId;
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
    final target = state.view?.classroom.classroomId;
    if (target == null) return const Left(StorageFailure());
    if (!_drafting(target)) {
      final started = await startDraft();
      if (started.isLeft()) return started;
      if (!_drafting(target)) return const Left(StorageFailure());
    }
    return setCells(TimetableCopyPlan.of(state.view!, source).changes);
  }

  Future<Either<Failure, Unit>> abandonDraft() => _edit((editor, view) async {
    final result = await editor.abandon(view);
    if (result.isRight()) clearUndo();
    return result;
  });

  /// En ligne, avec la révision lue ; après, ou sur TIMETABLE_DRAFT_CHANGED,
  /// les flux sont re-tirés (la tentative suivante a la bonne révision).
  Future<Either<Failure, Unit>> publish() async {
    final result = await _edit((editor, view) => editor.publish(view));
    if (result.isRight()) clearUndo();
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
      await refresh();
    }
    return result;
  }

  /// « Reprendre ces modifications dans un nouveau brouillon » : un brouillon
  /// commence (ou le brouillon ouvert les reçoit), les gestes refusés y sont
  /// rejoués, puis effacés — jamais avant d'être écrits.
  Future<Either<Failure, Unit>> resumeEnded() async {
    final view = state.view;
    if (view == null || view.ended.isEmpty) return const Right(unit);
    final target = view.classroom.classroomId;
    if (!view.hasDraft) {
      final started = await startDraft();
      if (started.isLeft()) return started;
    }
    if (!_drafting(target)) return const Left(StorageFailure());
    final current = state.view!;
    final slots = {for (final s in current.slots) s.id: s};
    final courses = {for (final c in current.programme) c.coursId: c};
    final result = await setCells([
      for (final c in view.ended)
        // Un cours sorti du programme ne se rejoue pas en « libérer ».
        if (slots[c.slotId] case final slot?)
          if (c.coursId == null || courses.containsKey(c.coursId))
            CellChange(c.day, slot, courses[c.coursId]),
    ]);
    if (result.isRight()) {
      await reader.discard(view.ended);
      await reloadView();
    }
    return result;
  }

  Future<void> discardEnded() async {
    final view = state.view;
    if (view == null) return;
    await reader.discard(view.ended);
    await reloadView();
  }

  Future<Either<Failure, Unit>> _edit(
    Future<Either<Failure, Unit>> Function(TimetableEditor, ClassTimetableView)
    gesture,
  ) async {
    final editor = this.editor;
    final view = state.view;
    if (editor == null || view == null || state.busy) {
      return const Left(StorageFailure());
    }
    emit(state.copyWith(busy: true));
    try {
      final result = await gesture(editor, view);
      // Le point d'état des classes suit le brouillon ouvert ou clos.
      await refresh();
      return result;
    } finally {
      settle(undoDepth: undoDepth);
    }
  }
}
