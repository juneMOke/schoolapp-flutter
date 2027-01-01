import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:uuid/uuid.dart';

enum ResultsRemindStatus { idle, sending, sent, failure }

class ResultsClassFillingState extends Equatable {
  final String? classroomId;
  final ResultsClassFilling? value;
  final Failure? failure;
  final ResultsRemindStatus remind;
  final ResultsReminder? reminder;
  final Failure? remindFailure;

  const ResultsClassFillingState({
    this.classroomId,
    this.value,
    this.failure,
    this.remind = ResultsRemindStatus.idle,
    this.reminder,
    this.remindFailure,
  });

  ResultsClassFillingState _reminding(
    ResultsRemindStatus status, {
    ResultsReminder? reminder,
    Failure? failure,
  }) => ResultsClassFillingState(
    classroomId: classroomId,
    value: value,
    remind: status,
    reminder: reminder,
    remindFailure: failure,
  );

  @override
  List<Object?> get props => [
    classroomId,
    value,
    failure,
    remind,
    reminder,
    remindFailure,
  ];
}

/// « Ce qui manque » dans une classe (R8, R9), et la relance de ses
/// enseignants (R10). En ligne seulement.
class ResultsClassFillingCubit extends Cubit<ResultsClassFillingState> {
  final ResultsDashboardRepository _repository;
  final String Function() _newId;
  int _ticket = 0;

  /// Gardé d'un essai à l'autre : un réseau qui coupe ne relance pas deux fois.
  String? _gesteId;

  ResultsClassFillingCubit(this._repository, {String Function()? newId})
    : _newId = newId ?? const Uuid().v4,
      super(const ResultsClassFillingState());

  Future<void> load(String classroomId, {String? cibleKey}) async {
    final ticket = ++_ticket;
    if (classroomId != state.classroomId) _gesteId = null;
    emit(
      ResultsClassFillingState(
        classroomId: classroomId,
        value: classroomId == state.classroomId ? state.value : null,
      ),
    );
    final result = await _repository.classFilling(
      classroomId,
      cibleKey: cibleKey,
    );
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (f) => ResultsClassFillingState(classroomId: classroomId, failure: f),
        (v) => ResultsClassFillingState(classroomId: classroomId, value: v),
      ),
    );
  }

  Future<void> remind() async {
    final value = state.value;
    final key = value?.stage.cibleKey;
    if (value == null ||
        key == null ||
        state.remind == ResultsRemindStatus.sending) {
      return;
    }
    emit(state._reminding(ResultsRemindStatus.sending));
    final result = await _repository.remind(
      classroomId: value.classe.classroomId,
      cibleKey: key,
      gesteId: _gesteId ??= _newId(),
    );
    if (isClosed) return;
    emit(
      result.fold(
        (f) => state._reminding(ResultsRemindStatus.failure, failure: f),
        (r) {
          _gesteId = null;
          return state._reminding(ResultsRemindStatus.sent, reminder: r);
        },
      ),
    );
  }

  /// Quitte l'écran de relance : l'erreur affichée ne revient pas.
  void clearRemind() => emit(state._reminding(ResultsRemindStatus.idle));
}
