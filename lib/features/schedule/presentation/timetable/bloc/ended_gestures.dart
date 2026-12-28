import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';

/// Les gestes d'un brouillon clos ailleurs : repris, ou écartés.
mixin EndedGestures on Cubit<ClassTimetableState> {
  ClassTimetableReader get reader;
  Future<void> reloadView();
  Future<Either<Failure, Unit>> startDraft();
  Future<Either<Failure, Unit>> setCells(List<CellChange> changes);

  /// « Reprendre ces modifications dans un nouveau brouillon » : un brouillon
  /// commence (ou le brouillon ouvert les reçoit), les gestes refusés y sont
  /// rejoués, puis effacés.
  Future<Either<Failure, Unit>> resumeEnded() async {
    final view = state.view;
    if (view == null || view.ended.isEmpty) return const Right(unit);
    if (!view.hasDraft) {
      final started = await startDraft();
      if (started.isLeft()) return started;
    }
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
}
