import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';

class StudentDocumentsState extends Equatable {
  final bool loaded;
  final bool busy;
  final List<StudentDocument> documents;

  /// Les classes dont on demande le bulletin (sous le niveau visé).
  final List<ReportCardLevel> reportCardLevels;

  /// Dernier échec d'écriture (ajout, retrait), à dire une fois.
  final Failure? failure;

  const StudentDocumentsState({
    this.loaded = false,
    this.busy = false,
    this.documents = const [],
    this.reportCardLevels = const [],
    this.failure,
  });

  /// Les bulletins d'une classe : même `levelKey`, d'une année à l'autre.
  List<StudentDocument> reportCardsOf(ReportCardLevel level) => [
    for (final d in documents)
      if (d.kind == StudentDocumentKind.reportCard &&
          d.level?.levelKey == level.levelKey)
        d,
  ];

  /// Bulletins sans classe ou d'une classe hors de la liste.
  List<StudentDocument> get otherReportCards {
    final keys = {for (final l in reportCardLevels) l.levelKey};
    return [
      for (final d in documents)
        if (d.kind == StudentDocumentKind.reportCard &&
            !keys.contains(d.level?.levelKey))
          d,
    ];
  }

  List<StudentDocument> of(StudentDocumentKind kind) => [
    for (final d in documents)
      if (d.kind == kind) d,
  ];

  StudentDocumentsState copyWith({
    bool? loaded,
    bool? busy,
    List<StudentDocument>? documents,
    List<ReportCardLevel>? reportCardLevels,
    Failure? failure,
  }) => StudentDocumentsState(
    loaded: loaded ?? this.loaded,
    busy: busy ?? this.busy,
    documents: documents ?? this.documents,
    reportCardLevels: reportCardLevels ?? this.reportCardLevels,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    loaded,
    busy,
    documents,
    reportCardLevels,
    failure,
  ];
}

/// Les pièces jointes d'un élève à l'étape « Pièces » (R10). Chaque ajout ou
/// retrait s'écrit aussitôt sur l'appareil : l'étape n'a rien à enregistrer.
class StudentDocumentsCubit extends Cubit<StudentDocumentsState> {
  final LoadStudentDocumentsUseCase _load;
  final AddStudentDocumentUseCase _add;
  final RemoveStudentDocumentUseCase _remove;
  final LoadReportCardLevelsUseCase? _levels;

  StudentDocumentsCubit({
    required LoadStudentDocumentsUseCase load,
    required AddStudentDocumentUseCase add,
    required RemoveStudentDocumentUseCase remove,
    LoadReportCardLevelsUseCase? levels,
  }) : _load = load,
       _levels = levels,
       _add = add,
       _remove = remove,
       super(const StudentDocumentsState());

  /// Les classes de bulletins sous [targetLevelId], une fois par étape.
  Future<void> loadLevels(String? targetLevelId) async {
    final levels = await _levels?.call(targetLevelId) ?? const [];
    if (isClosed) return;
    emit(state.copyWith(reportCardLevels: levels));
  }

  Future<void> load(String studentId) async {
    final result = await _load(studentId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loaded: true, failure: failure)),
      (documents) => emit(state.copyWith(loaded: true, documents: documents)),
    );
  }

  Future<bool> add({
    required String studentId,
    required String? academicYearId,
    required StudentDocumentKind kind,
    ReportCardLevel? level,
    required CapturedDocument document,
  }) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true));
    final result = await _add(
      studentId: studentId,
      academicYearId: academicYearId,
      kind: kind,
      level: level,
      document: document,
    );
    if (isClosed) return false;
    return _after(result.fold((f) => f, (_) => null), studentId);
  }

  Future<bool> remove(StudentDocument document) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true));
    final result = await _remove(document);
    if (isClosed) return false;
    return _after(result.fold((f) => f, (_) => null), document.studentId);
  }

  Future<bool> _after(Failure? failure, String studentId) async {
    if (failure != null) {
      emit(state.copyWith(busy: false, failure: failure));
      return false;
    }
    await load(studentId);
    if (isClosed) return false;
    emit(state.copyWith(busy: false));
    return true;
  }
}
