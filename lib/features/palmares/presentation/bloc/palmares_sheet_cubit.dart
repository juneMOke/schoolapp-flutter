import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';

/// L'élève ouvert (R6). Sans [cibleKey], il attend que la page connaisse son
/// temps (adresse à l'ouverture).
typedef PalmaresSheetQuestion = ({
  String classroomId,
  String studentId,
  String? cibleKey,
});

class PalmaresSheetState extends Equatable {
  final PalmaresSheetQuestion? question;

  /// La feuille de cotes de la classe de l'élève : ses points par branche.
  final Palmares? grid;
  final Failure? failure;

  const PalmaresSheetState({this.question, this.grid, this.failure});

  /// La fenêtre peut s'ouvrir : l'élève et le temps sont connus.
  bool get ready => question?.cibleKey != null;

  @override
  List<Object?> get props => [question, grid, failure];
}

/// Le détail d'un élève. Toute la classe arrive d'un coup : passer à l'élève
/// suivant ne redemande rien.
class PalmaresSheetCubit extends Cubit<PalmaresSheetState> {
  final PalmaresRepository _repository;
  int _ticket = 0;

  PalmaresSheetCubit(this._repository) : super(const PalmaresSheetState());

  Future<void> open(PalmaresSheetQuestion question) async {
    final last = state.question;
    final same =
        state.grid != null &&
        last?.classroomId == question.classroomId &&
        last?.cibleKey == question.cibleKey;
    if (same) {
      emit(PalmaresSheetState(question: question, grid: state.grid));
      return;
    }
    final ticket = ++_ticket;
    emit(PalmaresSheetState(question: question));
    if (question.cibleKey == null) return;
    final result = await _repository.grid(
      PalmaresQuery(
        classroomId: question.classroomId,
        cibleKey: question.cibleKey,
      ),
    );
    if (isClosed || ticket != _ticket) return;
    // L'élève a pu changer pendant l'attente : la classe est la même.
    final current = state.question ?? question;
    emit(
      result.fold(
        (failure) => PalmaresSheetState(question: current, failure: failure),
        (grid) => PalmaresSheetState(question: current, grid: grid),
      ),
    );
  }

  /// Un autre élève de la même classe, même pendant le chargement.
  void show(String studentId) {
    final question = state.question;
    if (question == null) return;
    emit(
      PalmaresSheetState(
        question: (
          classroomId: question.classroomId,
          studentId: studentId,
          cibleKey: question.cibleKey,
        ),
        grid: state.grid,
        failure: state.failure,
      ),
    );
  }

  Future<void> retry() {
    final question = state.question;
    return question == null ? Future.value() : open(question);
  }

  void clear() {
    _ticket++;
    emit(const PalmaresSheetState());
  }
}
