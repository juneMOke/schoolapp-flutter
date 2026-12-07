import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_api.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/documents/data/utils/pdf_response_reader.dart';

class BulletinsRepositoryImpl implements BulletinsRepository {
  final BulletinsApi api;
  final ConnectivityService connectivity;

  const BulletinsRepositoryImpl({
    required this.api,
    required this.connectivity,
  });

  static const _offline = NetworkFailure('Offline: bulletins skipped');

  @override
  Future<Either<Failure, ClotureResult>> cloturer(BulletinCible cible) =>
      _guard(
        () async =>
            Right(BulletinsWire.cloture(await api.cloturer(cible.toQuery()))),
      );

  @override
  Future<Either<Failure, List<BulletinScelle>>> bulletins(
    BulletinCible cible,
  ) => _guard(
    () async =>
        Right(BulletinsWire.bulletins(await api.bulletins(cible.toQuery()))),
  );

  @override
  Future<Either<Failure, PrintableDocument>> bulletinPdf(String bulletinId) =>
      _guard(
        () async => PdfResponseReader.read(
          await api.bulletinPdf(bulletinId),
          fallbackFileName: 'bulletin.pdf',
        ),
      );

  @override
  Future<Either<Failure, PrintableDocument>> classePdf(BulletinCible cible) =>
      _guard(
        () async => PdfResponseReader.read(
          await api.classePdf(cible.toQuery()),
          fallbackFileName: 'bulletins.pdf',
        ),
      );

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  Future<Either<Failure, T>> _guard<T>(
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
