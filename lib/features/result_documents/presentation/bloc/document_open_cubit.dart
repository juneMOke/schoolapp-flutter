import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';

class DocumentOpenState extends Equatable {
  /// Change à chaque issue : l'écran ouvre une fois ce qui arrive.
  final int ticket;

  /// Le document en cours d'ouverture.
  final String? busyId;

  /// Le document lu ; plusieurs fichiers se choisissent avant de s'ouvrir.
  final ResultDocument? document;
  final PrintableDocument? printable;
  final Failure? failure;

  const DocumentOpenState({
    this.ticket = 0,
    this.busyId,
    this.document,
    this.printable,
    this.failure,
  });

  @override
  List<Object?> get props => [ticket, busyId, document, printable, failure];
}

/// Rouvre un document généré : ses fichiers d'abord, puis le PDF.
class DocumentOpenCubit extends Cubit<DocumentOpenState> {
  final ResultDocumentsRepository _repository;

  DocumentOpenCubit(this._repository) : super(const DocumentOpenState());

  Future<void> open(String id) async {
    if (state.busyId != null) return;
    emit(DocumentOpenState(ticket: state.ticket, busyId: id));
    final result = await _repository.document(id);
    if (isClosed) return;
    final document = result.toOption().toNullable();
    if (document == null) {
      return _settle(failure: result.fold((f) => f, (_) => null));
    }
    if (!document.canOpen || document.files.isEmpty) {
      return _settle(failure: const ResultDocumentExpiredFailure());
    }
    if (document.files.length > 1) return _settle(document: document);
    return _read(document, document.files.single);
  }

  Future<void> openFile(ResultDocument document, ResultDocumentFile file) {
    if (state.busyId != null) return Future.value();
    emit(DocumentOpenState(ticket: state.ticket, busyId: document.id));
    return _read(document, file);
  }

  Future<void> _read(ResultDocument document, ResultDocumentFile file) async {
    final result = await _repository.file(document.id, file.rank);
    if (isClosed) return;
    result.fold(
      (failure) => _settle(failure: failure),
      (printable) => _settle(document: document, printable: printable),
    );
  }

  void _settle({
    ResultDocument? document,
    PrintableDocument? printable,
    Failure? failure,
  }) => emit(
    DocumentOpenState(
      ticket: state.ticket + 1,
      document: document,
      printable: printable,
      failure: failure,
    ),
  );
}
