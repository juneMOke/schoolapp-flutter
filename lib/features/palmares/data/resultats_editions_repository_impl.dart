import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_api.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';

class ResultatsEditionsRepositoryImpl implements ResultatsEditionsRepository {
  final ResultatsEditionsApi api;
  final ConnectivityService connectivity;

  const ResultatsEditionsRepositoryImpl({
    required this.api,
    required this.connectivity,
  });

  static const _offline = NetworkFailure('Offline: resultats editions skipped');

  @override
  Future<Either<Failure, Palmares>> palmares(PalmaresQuery query) => _guard(
    () async => PalmaresWire.parse(await api.palmares(query.toQuery())),
  );

  @override
  Future<Either<Failure, PrintableDocument>> palmaresPdf(PalmaresQuery query) =>
      _guard(() => api.palmaresPdf(query.toQuery()));

  @override
  Future<Either<Failure, PrintableDocument>> ficheCours(
    String coursId, {
    required bool vierge,
  }) => _guard(() => api.ficheCours(coursId, vierge: vierge));

  @override
  Future<Either<Failure, PrintableDocument>> ficheEtape(
    String classroomId, {
    required String colonneId,
    required bool examen,
  }) => _guard(
    () => api.ficheEtape(classroomId, colonneId: colonneId, examen: examen),
  );

  @override
  Future<Either<Failure, PrintableDocument>> fichesClasse(
    String classroomId, {
    required bool vierge,
  }) => _guard(() => api.fichesClasse(classroomId, vierge: vierge));

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    if (!await connectivity.isOnline()) return const Left(_offline);
    try {
      return Right(await call());
    } on DioException catch (e) {
      // Un statut que l'intercepteur ne traduit pas (406, 415…) reste une
      // réponse du serveur, pas une panne de réseau.
      return Left(ApiErrorParser.failureOf(e));
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }
}
