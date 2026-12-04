import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_book_refusal.dart';

/// Un appel du carnet rendu en `Either`, qui garde le refus nommé
/// (`detailCode`) : l'intercepteur réduirait sinon tout 409 à un conflit
/// muet. Le reste (réseau, 401, 403 sans code, 5xx) suit [guardOnline].
Future<Either<Failure, T>> guardReceiptBook<T>(
  Future<T> Function() call,
) async {
  try {
    return Right(await call());
  } on DioException catch (e) {
    final refusal = ReceiptBookRefusal.fromDetailCode(
      ApiErrorParser.detailCodeOf(e.response),
    );
    if (refusal != null) return Left(ReceiptBookRefusalFailure(refusal));
    return guardOnline<T>(() => Future.error(e));
  } catch (e) {
    return guardOnline<T>(() => Future.error(e));
  }
}
