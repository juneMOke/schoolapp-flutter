import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_api.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_local_store.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_liste.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/documents/data/utils/pdf_response_reader.dart';

class BulletinsRepositoryImpl implements BulletinsRepository {
  final BulletinsApi api;
  final ConnectivityService connectivity;
  final BulletinsLocalStore local;

  const BulletinsRepositoryImpl({
    required this.api,
    required this.connectivity,
    required this.local,
  });

  static const _offline = NetworkFailure('Offline: bulletins skipped');

  // ── Clôture : en ligne seulement ───────────────────────────────────────────

  @override
  Future<Either<Failure, ClotureTask>> cloturer(BulletinCible cible) =>
      _online(() async => Right(_task(await api.cloturer(cible.toQuery()))));

  @override
  Future<Either<Failure, ClotureTask>> cloture(String clotureId) =>
      _online(() async => Right(_task(await api.cloture(clotureId))));

  static ClotureTask _task(Response<Object?> response) => BulletinsWire.cloture(
    response.data,
    relance: BulletinsWire.retryAfter(response.headers.value('retry-after')),
  );

  // ── Liste : lue en ligne, gardée ───────────────────────────────────────────

  @override
  Future<Either<Failure, BulletinsListe>> bulletins(BulletinCible cible) async {
    final cached = await local.readList(cible.classroomId, cible.id);
    BulletinsListe? fromCache() {
      if (cached == null) return null;
      try {
        return BulletinsListe(
          bulletins: BulletinsWire.bulletins(cached.payload),
          horsLigne: true,
          recueLe: cached.fetchedAt,
        );
      } on FormatException {
        return null;
      }
    }

    if (!await connectivity.isOnline()) {
      final copy = fromCache();
      return copy == null ? const Left(_offline) : Right(copy);
    }
    try {
      var response = await api.bulletins(
        cible.toQuery(),
        // Sans copie, un 304 ne laisserait rien à afficher.
        etag: cached?.etag,
      );
      if (response.statusCode == 304) {
        final copy = fromCache();
        if (copy == null) {
          // La copie ne se relit plus : la liste entière, sans ETag.
          response = await api.bulletins(cible.toQuery());
        } else {
          await local.writeList(
            classroomId: cible.classroomId,
            cibleId: cible.id,
            payload: null,
            etag: cached?.etag,
          );
          return Right(BulletinsListe(bulletins: copy.bulletins));
        }
      }
      final bulletins = BulletinsWire.bulletins(response.data);
      await local.writeList(
        classroomId: cible.classroomId,
        cibleId: cible.id,
        payload: response.data,
        etag: response.headers.value('etag'),
      );
      return Right(BulletinsListe(bulletins: bulletins));
    } on DioException catch (e) {
      final failure = ApiErrorParser.failureOf(e);
      final copy = failure is NetworkFailure || failure is ServerFailure
          ? fromCache()
          : null;
      return copy == null ? Left(failure) : Right(copy);
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }

  // ── PDF : la copie gardée d'abord, vérifiée par son empreinte ─────────────

  @override
  Future<bool> detientPdf(BulletinScelle bulletin) async {
    final documentId = bulletin.editiqueDocumentId;
    final empreinte = bulletin.empreinte;
    if (documentId == null || empreinte == null) return false;
    return local.holdsPdf(BulletinsLocalStore.eleveKey(documentId), empreinte);
  }

  @override
  Future<Either<Failure, PrintableDocument>> bulletinPdf(
    BulletinScelle bulletin,
  ) async {
    final documentId = bulletin.editiqueDocumentId;
    final fileName = 'bulletin-${bulletin.numero ?? bulletin.id}.pdf';
    if (documentId == null) {
      return _fetchPdf(
        key: null,
        fileName: fileName,
        call: (etag) => api.bulletinPdf(bulletin.id),
      );
    }
    final key = BulletinsLocalStore.eleveKey(documentId);
    final empreinte = bulletin.empreinte;
    // Une pièce scellée ne change jamais : de la bonne empreinte, la copie
    // suffit, en ligne comme hors ligne.
    if (empreinte != null) {
      final copy = await local.readPdf(key, expectedSha256: empreinte);
      if (copy != null) return Right(_document(copy.bytes, fileName, bulletin));
    }
    return _fetchPdf(
      key: key,
      fileName: fileName,
      expectedSha256: empreinte,
      reference: bulletin.numero,
      call: (etag) => api.bulletinPdf(bulletin.id, etag: etag),
    );
  }

  @override
  Future<Either<Failure, PrintableDocument>> classePdf(BulletinCible cible) =>
      _fetchPdf(
        key: BulletinsLocalStore.classeKey(cible.classroomId, cible.id),
        fileName: 'bulletins.pdf',
        call: (etag) => api.classePdf(cible.toQuery(), etag: etag),
      );

  /// Le serveur, avec l'`ETag` de la copie s'il y en a une ; `304` ⇒ la
  /// copie. Hors ligne, ou réseau coupé : la copie, sinon l'échec.
  Future<Either<Failure, PrintableDocument>> _fetchPdf({
    required String? key,
    required String fileName,
    required Future<Response<List<int>>> Function(String? etag) call,
    String? expectedSha256,
    String? reference,
  }) async {
    Future<Either<Failure, PrintableDocument>> copyOr(Failure failure) async {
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

    if (!await connectivity.isOnline()) return copyOr(_offline);
    try {
      final etag = key == null ? null : await local.pdfEtag(key);
      var response = await call(etag);
      if (response.statusCode == 304 && key != null) {
        final copy = await copyOr(const ServerFailure('No local copy'));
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

  static PrintableDocument _document(
    Uint8List bytes,
    String fileName,
    BulletinScelle bulletin,
  ) => PrintableDocument(
    bytes: bytes,
    fileName: fileName,
    reference: bulletin.numero,
  );

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  Future<Either<Failure, T>> _online<T>(
    Future<Either<Failure, T>> Function() call,
  ) async {
    if (!await connectivity.isOnline()) return const Left(_offline);
    try {
      return await call();
    } on DioException catch (e) {
      return Left(ApiErrorParser.failureOf(e));
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }
}
