import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';

/// Celui qui paie, tel qu'il partira sur le reçu (R8).
class CollectPayerInput {
  final String lastName;
  final String? middleName;
  final String firstName;
  final String? phone;

  /// Valeur de fil (FATHER, MOTHER, UNCLE, GRANDPARENT, SIBLING, OTHER).
  final String? relationship;

  const CollectPayerInput({
    required this.lastName,
    this.middleName,
    required this.firstName,
    this.phone,
    this.relationship,
  });
}

/// Ce que le tiroir verra vraiment : le perçu par devise et la monnaie
/// rendue, tels que le versement les écrira (un seul arrondi au 500 FC par
/// couple de devises — contrat §2.2).
class CollectCash extends Equatable {
  final MoneyBag collected;
  final Money? changeGiven;

  const CollectCash({required this.collected, this.changeGiven});

  @override
  List<Object?> get props => [collected, changeGiven];
}

/// Compose et écrit l'encaissement v2 (local d'abord, puis outbox) : un
/// versement, un numéro de reçu (contrat §2.1).
abstract interface class CollectRecorder {
  /// L'aperçu et le verdict, sans rien écrire.
  Either<Failure, CollectCash> preview({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
  });

  /// Écrit ; rend l'id du versement.
  Future<Either<Failure, String>> record({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  });

  /// Annule le versement de [correction] et écrit son remplaçant, en un seul
  /// geste ; rend l'id du remplaçant. Un refus n'a rien annulé.
  Future<Either<Failure, String>> replace({
    required CollectCorrection correction,
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  });
}

/// Le reste d'un frais coché a changé depuis l'ouverture de la page (un
/// versement d'un autre poste vient de descendre) : rien n'est écrit.
class CollectBalanceChangedFailure extends ValidationFailure {
  const CollectBalanceChangedFailure() : super('Balance changed');
}

/// Le versement à corriger n'est pas sur la tablette, ou n'est pas en
/// espèces : la correction ne s'ouvre pas, et rien n'est annulé.
class CollectOriginMissingFailure extends StorageFailure {
  const CollectOriginMissingFailure() : super('Origin missing');
}

/// Le compte de l'élève choisi pour recevoir le versement ne se lit pas.
class CollectStudentUnreadableFailure extends StorageFailure {
  const CollectStudentUnreadableFailure() : super('Student unreadable');
}
