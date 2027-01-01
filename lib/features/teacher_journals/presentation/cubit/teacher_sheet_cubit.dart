import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';

class TeacherSheetState extends Equatable {
  final String? teacherId;
  final DateTime? monday;
  final JournalsLoad load;
  final Failure? failure;

  /// La dernière fiche lue ; d'un autre enseignant ou d'une autre semaine,
  /// elle est déjà partie.
  final TeacherJournalSheet? sheet;

  const TeacherSheetState({
    this.teacherId,
    this.monday,
    this.load = JournalsLoad.loading,
    this.failure,
    this.sheet,
  });

  @override
  List<Object?> get props => [teacherId, monday, load, failure, sheet];
}

/// La semaine d'un enseignant : ses séances, le visa, les remarques.
class TeacherSheetCubit extends Cubit<TeacherSheetState> {
  final TeacherJournalsRepository _repository;
  int _seq = 0;

  TeacherSheetCubit(this._repository) : super(const TeacherSheetState());

  void _set(TeacherSheetState next) {
    if (!isClosed) emit(next);
  }

  /// [monday] nul : la semaine en cours.
  void show(String teacherId, DateTime? monday) {
    if (teacherId == state.teacherId && monday == state.monday) return;
    _set(TeacherSheetState(teacherId: teacherId, monday: monday));
    unawaited(load());
  }

  /// [quiet] : après un geste, l'écran garde ce qu'il montre.
  Future<void> load({bool quiet = false}) async {
    final TeacherSheetState(:teacherId, :monday) = state;
    if (teacherId == null) return;
    final seq = ++_seq;
    if (!quiet && state.load == JournalsLoad.failure) {
      _set(TeacherSheetState(teacherId: teacherId, monday: monday));
    }
    final result = await _repository.sheet(teacherId, monday: monday);
    if (seq != _seq) return;
    result.fold(
      (failure) {
        if (quiet) return;
        _set(
          TeacherSheetState(
            teacherId: teacherId,
            monday: monday,
            load: JournalsLoad.failure,
            failure: failure,
          ),
        );
      },
      (sheet) => _set(
        TeacherSheetState(
          teacherId: teacherId,
          monday: monday,
          load: JournalsLoad.ready,
          sheet: sheet,
        ),
      ),
    );
  }

  /// Rend l'échec, ou nul une fois la journée visée et la fiche relue.
  Future<Failure?> sign(DateTime day) async =>
      (await _repository.sign(state.teacherId!, day)).fold(_failed, _done);

  Future<Failure?> unsign(DateTime day) async =>
      (await _repository.unsign(state.teacherId!, day)).fold(_failed, _done);

  Future<Failure?> remark({
    required String id,
    required DateTime date,
    required String text,
    String? courseId,
    String? timeSlotId,
  }) async => (await _repository.remark((
    id: id,
    teacherId: state.teacherId!,
    date: date,
    courseId: courseId,
    timeSlotId: timeSlotId,
    text: text,
  ))).fold(_failed, _done);

  static Future<Failure?> _failed(Failure failure) async => failure;

  /// La fiche relue avant de rendre la main : le geste se voit aussitôt.
  Future<Failure?> _done(Object? _) async {
    await load(quiet: true);
    return null;
  }
}
