import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';

/// Ce qu'un élève a reçu de l'école, toutes années confondues, du plus récent
/// au plus ancien. Un élève inconnu donne une page vide.
abstract class StudentDeliveryRepository {
  static const int pageSize = 10;

  Future<Either<Failure, StudentDeliveryPage>> page(
    String studentId, {
    String? cursor,
    int limit = pageSize,
  });
}
