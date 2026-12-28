import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_printer.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_resources.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';

/// L'impression de la version publiée.
mixin TimetablePrinting on Cubit<ClassTimetableState> {
  TimetablePrinter? get printer;
  PullCoordinator? get coordinator;
  Future<void> reloadView();

  /// Imprimer la version publiée (R16) : la pièce du serveur. Une version
  /// dépassée (TIMETABLE_VERSION_CHANGED) : l'en-tête est re-tiré, puis la
  /// demande repart une fois, avec la version courante.
  Future<Either<Failure, PrintableDocument>> printPublished() async {
    final printer = this.printer;
    final view = state.view;
    if (printer == null || view == null || state.busy) {
      return const Left(StorageFailure());
    }
    emit(state.copyWith(busy: true));
    try {
      final first = await printer.print(view);
      final stale = first.fold(
        (f) =>
            f is TimetableRefusalFailure &&
            f.code == 'TIMETABLE_VERSION_CHANGED',
        (_) => false,
      );
      final coordinator = this.coordinator;
      if (!stale || coordinator == null || isClosed) return first;
      await coordinator.pullSubset(kClassTimetableResources);
      await reloadView();
      final fresh = state.view;
      return fresh == null ? first : printer.print(fresh);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
