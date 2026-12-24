import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_api.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_cache_dao.dart';
import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';

/// Le serveur d'abord. La page de la classe seule a une copie : `304` la
/// reprend, une coupure l'affiche **datée** — pour la même question.
///
/// Un 401, 403, 404, 422 ou 500 ne se replie jamais sur la copie : un droit
/// retiré doit se voir retiré, une panne serveur n'est pas une coupure.
class ClassResultsRepositoryImpl implements ClassResultsRepository {
  final ClassResultsApi _api;
  final ClassResultsCacheDao _cache;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  ClassResultsRepositoryImpl({
    required ClassResultsApi api,
    required ClassResultsCacheDao cache,
    required ConnectivityService connectivity,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _cache = cache,
       _connectivity = connectivity,
       _now = now;

  static const _offlineFailure = NetworkFailure('Aucune connexion.');
  static const _unreadable = ServerFailure(
    'Résultats de la classe illisibles.',
  );

  @override
  Future<Either<Failure, ClassResults>> classResults({
    required String academicYearId,
    required String classroomId,
    String? cibleKey,
  }) async {
    ClassResultsCachedPayload? copy;
    try {
      copy = await _cache.read(
        academicYearId: academicYearId,
        classroomId: classroomId,
        cibleKey: cibleKey,
      );
    } catch (_) {
      copy = null; // Une copie illisible ne vaut pas mieux que pas de copie.
    }

    // La copie est lue d'abord : illisible (une mise à jour a changé le
    // format), elle n'existe pas — et son ETag ne part pas, sinon un 304
    // la ramènerait pour toujours.
    ClassResults? copied;
    if (copy != null) {
      try {
        copied = ClassResultsWire.classResults(copy.payload);
      } catch (_) {
        copy = null;
      }
    }

    Either<Failure, ClassResults> fromCopy(Failure failure) =>
        copied == null || copy == null
        ? Left(failure)
        : Right(copied.cached(copy.fetchedAt));

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) return fromCopy(_offlineFailure);

    final Response<Object?> response;
    try {
      response = await _api.classResults(
        _query(classroomId, cibleKey),
        etag: copy?.etag,
      );
    } on DioException catch (e) {
      if (e.error is NetworkFailure || e.response == null) {
        return fromCopy(_offlineFailure);
      }
      return Left(ApiErrorParser.failureOf(e));
    } catch (_) {
      return const Left(_unreadable);
    }

    if (response.statusCode == 304 && copied != null) {
      try {
        await _cache.touch(
          academicYearId: academicYearId,
          classroomId: classroomId,
          cibleKey: cibleKey,
          fetchedAt: _now(),
        );
      } catch (_) {
        // La copie reste bonne ; seule sa date n'a pas suivi.
      }
      return Right(copied);
    }

    final ClassResults value;
    final WireJson json;
    try {
      json = ResultsWireRead.map(response.data);
      value = ClassResultsWire.classResults(json);
    } catch (_) {
      return const Left(_unreadable);
    }
    // Rangée sous la cible demandée ET sous la cible servie : une première
    // ouverture sans cible (le défaut du serveur) se retrouve hors ligne
    // par l'adresse, qui porte la cible servie.
    for (final key in {cibleKey, value.entete.cibleKey}) {
      try {
        await _cache.write(
          academicYearId: academicYearId,
          classroomId: classroomId,
          cibleKey: key,
          payload: json,
          etag: response.headers.value('etag'),
          fetchedAt: _now(),
        );
      } catch (_) {
        // La réponse est en main : une copie qui bronche ne la fait pas perdre.
      }
    }
    return Right(value);
  }

  @override
  Future<Either<Failure, ClassResultsSheet>> sheet({
    required String classroomId,
    required String studentId,
    String? cibleKey,
  }) => _online(
    () async => ClassResultsWire.sheet(
      await _api.sheet(studentId, _query(classroomId, cibleKey)),
    ),
  );

  @override
  Future<Either<Failure, PrintableDocument>> rankingPdf({
    required String classroomId,
    required String cibleKey,
  }) => _online(() => _api.rankingPdf(_query(classroomId, cibleKey)));

  @override
  Future<Either<Failure, ClassResultsSpreadsheet>> rankingXlsx({
    required String classroomId,
    required String cibleKey,
  }) => _online(() => _api.rankingXlsx(_query(classroomId, cibleKey)));

  @override
  Future<Either<Failure, ClassResultsBulletin>> bulletin({
    required String classroomId,
    required String studentId,
    required String cibleKey,
  }) => _online(() => _api.bulletin(studentId, _query(classroomId, cibleKey)));

  @override
  Future<Either<Failure, PrintableDocument>> evolutionPdf({
    required String classroomId,
    required String studentId,
  }) =>
      _online(() => _api.evolutionPdf(studentId, {'classroomId': classroomId}));

  static Map<String, dynamic> _query(String classroomId, String? cibleKey) => {
    'classroomId': classroomId,
    'cibleKey': ?cibleKey,
    if (cibleKey == null) 'defaut': ResultsQuestion.defaultCible,
  };

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  Future<Either<Failure, T>> _online<T>(Future<T> Function() call) async {
    if (!await _connectivity.isOnline()) return const Left(_offlineFailure);
    return guardOnline(call);
  }
}
