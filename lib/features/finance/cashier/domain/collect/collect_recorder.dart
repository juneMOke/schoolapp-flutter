import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';

/// Celui qui paie, tel qu'il partira sur le reçu (R8).
class CollectPayerInput {
  final String lastName;
  final String? middleName;
  final String firstName;
  final String? phone;
  final String? relationship;

  const CollectPayerInput({
    required this.lastName,
    this.middleName,
    required this.firstName,
    this.phone,
    this.relationship,
  });
}

/// Écrit l'encaissement v2 (local d'abord, puis outbox) et rend l'id du
/// versement : un versement, un numéro de reçu (contrat §2.1).
abstract interface class CollectRecorder {
  Future<Either<Failure, String>> record({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  });
}
