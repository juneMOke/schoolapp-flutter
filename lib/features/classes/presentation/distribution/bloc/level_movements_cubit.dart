import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';

class LevelMovementsState extends Equatable {
  final String? levelId;

  /// Du plus récent au plus ancien ; `null` tant qu'ils ne sont pas lus.
  final List<ClassroomMovement>? movements;
  final Failure? failure;

  const LevelMovementsState({this.levelId, this.movements, this.failure});

  @override
  List<Object?> get props => [levelId, movements, failure];
}

/// L'historique du niveau ouvert, relu à chaque geste et à chaque tirage.
class LevelMovementsCubit extends Cubit<LevelMovementsState> {
  final ClassroomMovementRepository _repository;
  late final StreamSubscription<Set<String>> _changes;
  String? _yearId;

  LevelMovementsCubit(this._repository) : super(const LevelMovementsState()) {
    _changes = _repository.changes.listen((ids) {
      if (ids.isEmpty || ids.contains(state.levelId)) unawaited(reload());
    });
  }

  Future<void> open({required String yearId, required String? levelId}) async {
    if (levelId == state.levelId && yearId == _yearId) return;
    _yearId = yearId;
    emit(LevelMovementsState(levelId: levelId));
    await reload();
  }

  Future<void> reload() async {
    final levelId = state.levelId, yearId = _yearId;
    if (levelId == null || yearId == null) return;
    final result = await _repository.history(
      academicYearId: yearId,
      schoolLevelId: levelId,
    );
    if (isClosed || levelId != state.levelId || yearId != _yearId) return;
    emit(
      result.fold(
        (failure) => LevelMovementsState(
          levelId: levelId,
          movements: state.movements,
          failure: failure,
        ),
        (movements) =>
            LevelMovementsState(levelId: levelId, movements: movements),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
