import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/features/documents/data/utils/pdf_response_reader.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_api.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_wire.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';

class ResultDocumentsRepositoryImpl implements ResultDocumentsRepository {
  static const running = 'DOCUMENT_RUNNING';
  static const filesExpired = 'DOCUMENT_FILES_EXPIRED';

  final ResultDocumentsApi _api;
  final ConnectivityService _connectivity;

  const ResultDocumentsRepositoryImpl({
    required ResultDocumentsApi api,
    required ConnectivityService connectivity,
  }) : _api = api,
       _connectivity = connectivity;

  @override
  Future<Either<Failure, ResultDocumentPreview>> preview(
    String academicYearId,
    ResultDocumentChoice choice,
  ) => _online(
    () async => Right(
      ResultDocumentsWire.preview(
        await _api.preview(choice.toWire(academicYearId)),
      ),
    ),
  );

  @override
  Future<Either<Failure, ResultDocument>> generate(
    String academicYearId,
    ResultDocumentChoice choice, {
    required String id,
  }) => _online(
    () async => Right(
      ResultDocumentsWire.document(
        await _api.generate({'id': id, ...choice.toWire(academicYearId)}),
      ),
    ),
  );

  @override
  Future<Either<Failure, ResultDocument>> document(String id) => _online(
    () async => Right(ResultDocumentsWire.document(await _api.document(id))),
  );

  @override
  Future<Either<Failure, PrintableDocument>> file(String id, int rank) =>
      _online(
        () async => PdfResponseReader.read(
          await _api.file(id, rank),
          fallbackFileName: 'document-$rank.pdf',
        ),
      );

  @override
  Future<Either<Failure, ResultDocumentsPage>> history(
    String academicYearId,
    ResultDocumentsFilter filter, {
    required int page,
    required int size,
  }) => _online(
    () async => Right(
      ResultDocumentsWire.page(
        await _api.history({
          'academicYearId': academicYearId,
          ...filter.toQuery(),
          'page': page,
          'size': size,
        }),
      ),
    ),
  );

  Future<Either<Failure, T>> _online<T>(
    Future<Either<Failure, T>> Function() call,
  ) async {
    if (!await _connectivity.isOnline()) {
      return const Left(NetworkFailure('Aucune connexion.'));
    }
    try {
      return await call();
    } on DioException catch (e) {
      return Left(_failureOf(e));
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// L'intercepteur réduit un 409 à un conflit muet et ne connaît pas le
  /// 410 : le code du serveur se relit sur la réponse.
  static Failure _failureOf(DioException e) =>
      switch (ApiErrorParser.detailCodeOf(e.response)) {
        running => ResultDocumentRunningFailure(
          switch (ApiErrorParser.detailsOf(e.response)?['id']) {
            final String id => id,
            _ => null,
          },
        ),
        filesExpired => const ResultDocumentExpiredFailure(),
        _ => ApiErrorParser.failureOf(e),
      };
}
