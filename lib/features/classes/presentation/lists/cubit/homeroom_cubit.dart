import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';

class HomeroomState extends Equatable {
  /// `null` : en cours de lecture, ou en échec.
  final List<HomeroomCandidate>? teachers;

  /// L'échec de la lecture.
  final Failure? failure;

  /// L'échec de l'enregistrement ; les enseignants restent à l'écran.
  final Failure? saveFailure;
  final bool saving;
  final bool saved;

  const HomeroomState({
    this.teachers,
    this.failure,
    this.saveFailure,
    this.saving = false,
    this.saved = false,
  });

  @override
  List<Object?> get props => [teachers, failure, saveFailure, saving, saved];
}

/// Le choix du titulaire, en ligne de bout en bout.
class HomeroomCubit extends Cubit<HomeroomState> {
  final ClassListsRepository _repository;

  HomeroomCubit(this._repository) : super(const HomeroomState());

  Future<void> load() async {
    emit(const HomeroomState());
    final read = await _repository.teachers();
    if (isClosed) return;
    emit(
      read.fold(
        (failure) => HomeroomState(failure: failure),
        (teachers) => HomeroomState(teachers: teachers),
      ),
    );
  }

  Future<void> save(String classroomId, String? teacherId) async {
    if (state.saving || state.saved) return;
    final teachers = state.teachers;
    emit(HomeroomState(teachers: teachers, saving: true));
    final done = await _repository.setHomeroomTeacher(classroomId, teacherId);
    if (isClosed) return;
    emit(
      done.fold(
        (failure) => HomeroomState(teachers: teachers, saveFailure: failure),
        (_) => HomeroomState(teachers: teachers, saved: true),
      ),
    );
  }
}
