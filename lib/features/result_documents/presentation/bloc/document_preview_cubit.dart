import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';

class DocumentPreviewState extends Equatable {
  final String? academicYearId;

  /// La demande **posée** ; [preview] ne la décrit qu'une fois [loading]
  /// retombé.
  final ResultDocumentChoice? choice;
  final bool loading;

  /// Pendant un chargement, les chiffres précédents : ils défilent vers les
  /// nouveaux au lieu de clignoter.
  final ResultDocumentPreview? preview;
  final Failure? failure;

  const DocumentPreviewState({
    this.academicYearId,
    this.choice,
    this.loading = false,
    this.preview,
    this.failure,
  });

  /// Les chiffres répondent bien à [asked].
  bool answers(ResultDocumentChoice asked) =>
      !loading && preview != null && choice == asked;

  @override
  List<Object?> get props => [
    academicYearId,
    choice,
    loading,
    preview,
    failure,
  ];
}

/// L'aperçu du document choisi. Une réponse arrivée après un autre choix est
/// jetée.
class DocumentPreviewCubit extends Cubit<DocumentPreviewState> {
  final ResultDocumentsRepository _repository;
  int _ticket = 0;

  DocumentPreviewCubit(this._repository) : super(const DocumentPreviewState());

  Future<void> ensure(String academicYearId, ResultDocumentChoice choice) {
    if (state.academicYearId == academicYearId && state.choice == choice) {
      return Future.value();
    }
    return load(academicYearId, choice);
  }

  Future<void> load(String academicYearId, ResultDocumentChoice choice) async {
    final ticket = ++_ticket;
    // Un choix incomplet (élève pas encore nommé) n'a rien à montrer.
    if (!choice.isComplete) {
      emit(
        DocumentPreviewState(academicYearId: academicYearId, choice: choice),
      );
      return;
    }
    emit(
      DocumentPreviewState(
        academicYearId: academicYearId,
        choice: choice,
        loading: true,
        preview: state.academicYearId == academicYearId ? state.preview : null,
      ),
    );
    final result = await _repository.preview(academicYearId, choice);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => DocumentPreviewState(
          academicYearId: academicYearId,
          choice: choice,
          failure: failure,
        ),
        (preview) => DocumentPreviewState(
          academicYearId: academicYearId,
          choice: choice,
          preview: preview,
        ),
      ),
    );
  }

  Future<void> reload() {
    final year = state.academicYearId;
    final choice = state.choice;
    if (year == null || choice == null) return Future.value();
    return load(year, choice);
  }
}
