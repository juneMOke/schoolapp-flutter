import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_local_store.dart';
import 'package:school_app_flutter/features/documents/data/utils/pdf_response_reader.dart';

/// Un PDF de bulletin lu au serveur, gardé sur la tablette : l'`ETag` de la
/// copie part avec la demande, un `304` sert la copie, et sans réseau (ou
/// réseau coupé) la copie sert si elle existe.
class BulletinsPdfFetcher {
  final ConnectivityService connectivity;
  final BulletinsLocalStore local;

  const BulletinsPdfFetcher({required this.connectivity, required this.local});

  static const offline = NetworkFailure('Offline: bulletins skipped');

  /// Le serveur, avec l'`ETag` de la copie s'il y en a une ; `304` ⇒ la
  /// copie. Hors ligne, ou réseau coupé : la copie, sinon l'échec.
  Future<Either<Failure, PrintableDocument>> fetch({
    required String? key,
    required String fileName,
    required Future<Response<List<int>>> Function(String? etag) call,
    String? expectedSha256,
    String? reference,

    /// `false` : la copie ne sert qu'à un `304`, jamais à défaut de réseau.
    bool offlineCopy = true,
  }) async {
    Future<Either<Failure, PrintableDocument>> copyOr(
      Failure failure, {
      bool revalidated = false,
    }) async {
      if (!offlineCopy && !revalidated) return Left(failure);
      final copy = key == null
          ? null
          : await local.readPdf(key, expectedSha256: expectedSha256);
      if (copy == null) return Left(failure);
      return Right(
        PrintableDocument(
          bytes: copy.bytes,
          fileName: fileName,
          reference: reference,
        ),
      );
    }

    if (!await connectivity.isOnline()) return copyOr(offline);
    try {
      final etag = key == null ? null : await local.pdfEtag(key);
      var response = await call(etag);
      if (response.statusCode == 304 && key != null) {
        final copy = await copyOr(
          const ServerFailure('No local copy'),
          revalidated: true,
        );
        if (copy.isRight()) {
          await local.touchPdf(key);
          return copy;
        }
        // La copie annoncée ne se relit plus : la pièce entière, sans ETag.
        response = await call(null);
      }
      final read = PdfResponseReader.read(response, fallbackFileName: fileName);
      if (key != null) {
        await read.fold((_) async {}, (document) async {
          await local.putPdf(
            key: key,
            bytes: document.bytes,
            etag: response.headers.value('etag'),
            expectedSha256: expectedSha256,
          );
        });
      }
      return read;
    } on DioException catch (e) {
      final failure = ApiErrorParser.failureOf(e);
      if (failure is NetworkFailure || failure is ServerFailure) {
        return copyOr(failure);
      }
      return Left(failure);
    } catch (_) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }
}
