import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_api.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_pdf_fetcher.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_local_store.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_liste.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/documents/data/utils/pdf_response_reader.dart';

class BulletinsRepositoryImpl implements BulletinsRepository {
  final BulletinsApi api;
  final ConnectivityService connectivity;
  final BulletinsLocalStore local;

  final BulletinsPdfFetcher _pdf;

  BulletinsRepositoryImpl({
    required this.api,
    required this.connectivity,
    required this.local,
  }) : _pdf = BulletinsPdfFetcher(connectivity: connectivity, local: local);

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
    final fileName = 'bulletin-${bulletin.numeroImprime ?? bulletin.id}.pdf';
    if (documentId == null) {
      return _pdf.fetch(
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
    return _pdf.fetch(
      key: key,
      fileName: fileName,
      expectedSha256: empreinte,
      reference: bulletin.numeroImprime,
      call: (etag) => api.bulletinPdf(bulletin.id, etag: etag),
    );
  }

  @override
  Future<Either<Failure, PrintableDocument>> classePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  }) {
    final selection = studentIds != null && studentIds.isNotEmpty;
    return _pdf.fetch(
      // Seule la classe entière se garde : une sélection change à chaque fois.
      key: selection
          ? null
          : BulletinsLocalStore.classeKey(cible.classroomId, cible.id),
      fileName: 'bulletins.pdf',
      // Jamais de copie à défaut de réseau : une classe rescellée depuis
      // (rectificatifs) imprimerait d'anciennes pièces sans valeur. La copie
      // ne sert qu'à un `304`, que le serveur a confirmé.
      offlineCopy: false,
      call: (etag) => api.classePdf(
        cible.toQuery(studentIds: studentIds),
        etag: selection ? null : etag,
      ),
    );
  }

  @override
  Future<Either<Failure, PrintableDocument>> classeProvisoirePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  }) => _online(
    () async => PdfResponseReader.read(
      await api.classeProvisoirePdf(cible.toQuery(studentIds: studentIds)),
      fallbackFileName: 'bulletins-provisoires.pdf',
    ),
  );

  @override
  Future<Either<Failure, BulletinsPreparation>> preparation(
    BulletinCible cible,
  ) => _online(
    () async => Right(
      BulletinsWire.preparation((await api.preparation(cible.toQuery())).data),
    ),
  );

  @override
  Future<Either<Failure, RemiseResultat>> remettre(List<String> bulletinIds) =>
      _online(
        () async =>
            Right(BulletinsWire.remises((await api.remises(bulletinIds)).data)),
      );

  @override
  Future<Either<Failure, RemiseResultat>> annulerRemises(
    List<String> bulletinIds,
  ) => _online(
    () async => Right(
      BulletinsWire.remises((await api.annulerRemises(bulletinIds)).data),
    ),
  );

  @override
  Future<Either<Failure, List<BulletinCours>>> cours(String bulletinId) =>
      _online(
        () async =>
            Right(BulletinsWire.cours((await api.cours(bulletinId)).data)),
      );

  @override
  Future<Either<Failure, Unit>> declarerSansExamen(
    BulletinExamenManquant examen, {
    String motif = '',
  }) => _online(() async {
    await api.sansExamen(examen.coursId, {
      'periodeScolaireId': examen.periodeScolaireId,
      'sansExamen': true,
      if (motif.trim().isNotEmpty) 'motif': motif.trim(),
    });
    return const Right(unit);
  });

  @override
  Future<Either<Failure, List<BulletinEdition>>> editions(String bulletinId) =>
      _online(
        () async => Right(
          BulletinsWire.editions((await api.editions(bulletinId)).data),
        ),
      );

  @override
  Future<Either<Failure, PrintableDocument>> editionPdf(
    String bulletinId,
    BulletinEdition edition,
  ) async {
    final key = BulletinsLocalStore.eleveKey(edition.documentId);
    final fileName = 'bulletin-${edition.numeroImprime}.pdf';
    final empreinte = edition.empreinte;
    if (empreinte != null) {
      final copy = await local.readPdf(key, expectedSha256: empreinte);
      if (copy != null) {
        return Right(
          PrintableDocument(
            bytes: copy.bytes,
            fileName: fileName,
            reference: edition.numeroImprime,
          ),
        );
      }
    }
    return _pdf.fetch(
      key: key,
      fileName: fileName,
      expectedSha256: empreinte,
      reference: edition.numeroImprime,
      call: (etag) =>
          api.editionPdf(bulletinId, edition.documentId, etag: etag),
    );
  }

  static PrintableDocument _document(
    Uint8List bytes,
    String fileName,
    BulletinScelle bulletin,
  ) => PrintableDocument(
    bytes: bytes,
    fileName: fileName,
    reference: bulletin.numeroImprime,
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
