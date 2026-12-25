import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Le serveur d'abord, sa dernière réponse ensuite : `304` reprend la copie,
/// une coupure l'affiche **datée** — pour la même question seulement.
///
/// Un 401, un 403, un 422 ou un 500 ne se replient jamais sur la copie : un
/// droit retiré doit se voir retiré, et une panne serveur n'est pas une
/// coupure.
class ResultsCopiedReader {
  final ResultsDashboardCacheDao _cache;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  const ResultsCopiedReader({
    required ResultsDashboardCacheDao cache,
    required ConnectivityService connectivity,
    required DateTime Function() now,
  }) : _cache = cache,
       _connectivity = connectivity,
       _now = now;

  static const offline = NetworkFailure('Aucune connexion.');
  static const _unreadable = ServerFailure('Tableau de bord illisible.');

  /// La copie seule, datée : elle s'affiche tout de suite, le temps que
  /// [read] rende la réponse du serveur.
  Future<T?> last<T>({
    required String academicYearId,
    required ResultsQuestion question,
    required ResultsCachedView view,
    required T Function(Object? raw) decode,
    required T Function(T value, DateTime at) dated,
  }) async {
    try {
      final copy = await _cache.read(
        academicYearId: academicYearId,
        question: question,
        view: view,
      );
      return copy == null ? null : dated(decode(copy.payload), copy.fetchedAt);
    } catch (_) {
      return null; // Illisible : la page attend le serveur, comme sans copie.
    }
  }

  Future<Either<Failure, T>> read<T>({
    required String academicYearId,
    required ResultsQuestion question,
    required ResultsCachedView view,
    required Future<Response<Object?>> Function(
      Map<String, dynamic> query, {
      String? etag,
    })
    fetch,
    required T Function(Object? raw) decode,
    required T Function(T value, DateTime at) dated,
  }) async {
    ResultsCachedPayload? copy;
    try {
      copy = await _cache.read(
        academicYearId: academicYearId,
        question: question,
        view: view,
      );
    } catch (_) {
      copy = null; // Une copie illisible ne vaut pas mieux que pas de copie.
    }

    Either<Failure, T> fromCopy(Failure failure) {
      if (copy == null) return Left(failure);
      try {
        return Right(dated(decode(copy.payload), copy.fetchedAt));
      } catch (_) {
        return Left(failure);
      }
    }

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) return fromCopy(offline);

    final Response<Object?> response;
    try {
      response = await fetch(
        question.toQuery(academicYearId),
        etag: copy?.etag,
      );
    } on DioException catch (e) {
      if (e.error is NetworkFailure || e.response == null) {
        return fromCopy(offline);
      }
      return Left(ApiErrorParser.failureOf(e));
    } catch (_) {
      return const Left(_unreadable);
    }

    if (response.statusCode == 304 && copy != null) {
      try {
        final value = decode(copy.payload);
        await _cache.touch(
          academicYearId: academicYearId,
          question: question,
          view: view,
          fetchedAt: _now(),
        );
        return Right(value);
      } catch (_) {
        return const Left(_unreadable);
      }
    }

    final T value;
    final WireJson json;
    try {
      json = ResultsWireRead.map(response.data);
      value = decode(json);
    } catch (_) {
      // Réponse illisible : « erreur » plutôt qu'une page à zéro.
      return const Left(_unreadable);
    }
    try {
      await _cache.write(
        academicYearId: academicYearId,
        question: question,
        view: view,
        payload: json,
        etag: response.headers.value('etag'),
        fetchedAt: _now(),
      );
    } catch (_) {
      // La réponse est en main : une écriture de copie qui bronche ne la
      // fait pas perdre.
    }
    return Right(value);
  }
}
