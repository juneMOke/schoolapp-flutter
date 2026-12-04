import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';

/// Le registre des tablettes de l'école (direction, en ligne).
abstract class SchoolTabletsRepository {
  /// Toutes les tablettes, révoquées comprises, dans l'ordre d'enregistrement.
  Future<Either<Failure, List<SchoolTablet>>> list();

  /// Révoque [id] pour [reason] (exigé). Idempotent côté serveur : une
  /// tablette déjà révoquée est rendue telle quelle.
  Future<Either<Failure, SchoolTablet>> revoke(String id, String reason);
}
