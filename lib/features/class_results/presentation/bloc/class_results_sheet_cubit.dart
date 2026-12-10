import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';

typedef ClassResultsSheetQuestion = ({
  String classroomId,
  String studentId,
  String? cibleKey,
});

class ClassResultsSheetState extends Equatable {
  final ClassResultsSheetQuestion? question;
  final bool loading;
  final ClassResultsSheet? sheet;
  final Failure? failure;
  final int generation;

  const ClassResultsSheetState({
    this.question,
    this.loading = false,
    this.sheet,
    this.failure,
    this.generation = 0,
  });

  @override
  List<Object?> get props => [question, loading, sheet, failure, generation];
}

/// La fiche d'un élève, en ligne seulement. Une réponse arrivée après le
/// passage à un autre élève est jetée.
class ClassResultsSheetCubit extends Cubit<ClassResultsSheetState> {
  final ClassResultsRepository _repository;
  int _ticket = 0;

  ClassResultsSheetCubit(this._repository)
    : super(const ClassResultsSheetState());

  Future<void> load(ClassResultsSheetQuestion question) async {
    if (question == state.question && (state.loading || state.sheet != null)) {
      return;
    }
    final ticket = ++_ticket;
    final sameStudent =
        state.question?.studentId == question.studentId &&
        state.question?.classroomId == question.classroomId;
    emit(
      ClassResultsSheetState(
        question: question,
        loading: true,
        sheet: sameStudent ? state.sheet : null,
        generation: state.generation,
      ),
    );
    final result = await _repository.sheet(
      classroomId: question.classroomId,
      studentId: question.studentId,
      cibleKey: question.cibleKey,
    );
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        ClassResultsSheetState(
          question: question,
          failure: failure,
          generation: state.generation,
        ),
      ),
      (sheet) => emit(
        ClassResultsSheetState(
          question: question,
          sheet: sheet,
          generation: state.generation + 1,
        ),
      ),
    );
  }

  Future<void> retry() {
    final question = state.question;
    if (question == null) return Future.value();
    emit(const ClassResultsSheetState());
    return load(question);
  }

  /// Retour à la classe : la fiche se vide.
  void clear() {
    _ticket++;
    emit(const ClassResultsSheetState());
  }
}
