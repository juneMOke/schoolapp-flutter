import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';

typedef _Received = ({PrintableDocument document, bool sealed});

enum ClassResultsDocumentKind { bulletin, evolution }

class ClassResultsDocumentsState extends Equatable {
  /// Le document en préparation ; un seul à la fois.
  final ClassResultsDocumentKind? busy;

  /// Le dernier document reçu, à ouvrir une fois (`ticket` change).
  final ClassResultsDocumentKind? kind;
  final PrintableDocument? document;

  /// Bulletin : scellé (pièce en vigueur) ou provisoire.
  final bool sealed;
  final Failure? failure;
  final int ticket;

  /// L'élève du document : la fiche affichée a pu changer pendant la
  /// préparation (‹ ›) ; le titre le nomme pour ne pas les confondre.
  final String? studentName;

  const ClassResultsDocumentsState({
    this.busy,
    this.kind,
    this.document,
    this.sealed = false,
    this.failure,
    this.ticket = 0,
    this.studentName,
  });

  @override
  List<Object?> get props => [
    busy,
    kind,
    document,
    sealed,
    failure,
    ticket,
    studentName,
  ];
}

/// Les documents de la fiche, composés par le serveur (règle 14) : le
/// bulletin et la feuille d'évolution FE. ⚠️ FE consomme un numéro de pièce
/// à chaque appel : un second geste pendant qu'un document se prépare est
/// ignoré, jamais rejoué. Le classement CL passe par la visionneuse
/// PDF | Excel ([openClassRanking]), qui ne demande chaque format qu'une fois.
class ClassResultsDocumentsCubit extends Cubit<ClassResultsDocumentsState> {
  final ClassResultsRepository _repository;

  ClassResultsDocumentsCubit(this._repository)
    : super(const ClassResultsDocumentsState());

  bool get _busy => state.busy != null;

  Future<void> bulletin(
    String classroomId,
    String studentId,
    String cibleKey, {
    String? studentName,
  }) => _run(
    ClassResultsDocumentKind.bulletin,
    studentName,
    () async => (await _repository.bulletin(
      classroomId: classroomId,
      studentId: studentId,
      cibleKey: cibleKey,
    )).map((b) => (document: b.document, sealed: b.sealed)),
  );

  Future<void> evolution(
    String classroomId,
    String studentId, {
    String? studentName,
  }) => _run(
    ClassResultsDocumentKind.evolution,
    studentName,
    () async => (await _repository.evolutionPdf(
      classroomId: classroomId,
      studentId: studentId,
    )).map((d) => (document: d, sealed: false)),
  );

  Future<void> _run(
    ClassResultsDocumentKind kind,
    String? studentName,
    Future<Either<Failure, _Received>> Function() call,
  ) async {
    if (_busy) return;
    emit(ClassResultsDocumentsState(busy: kind, ticket: state.ticket));
    final result = await call();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        ClassResultsDocumentsState(
          kind: kind,
          failure: failure,
          ticket: state.ticket + 1,
          studentName: studentName,
        ),
      ),
      (value) => emit(
        ClassResultsDocumentsState(
          kind: kind,
          document: value.document,
          sealed: value.sealed,
          ticket: state.ticket + 1,
          studentName: studentName,
        ),
      ),
    );
  }
}
