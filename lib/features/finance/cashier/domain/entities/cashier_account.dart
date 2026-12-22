import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Une tranche (ou l'échéance unique) d'un frais de l'élève : une créance.
class AccountInstallment extends Equatable {
  final String chargeId;

  /// Rang dans le frais (1, 2, 3), `null` avant le palier v207 : l'ordre des
  /// échéances le remplace.
  final int? rank;
  final String label;
  final int expectedCents;

  /// Le payé du serveur, plus les versements locaux pas encore accusés.
  final int paidCents;
  final String currency;
  final String? dueAt;

  const AccountInstallment({
    required this.chargeId,
    required this.rank,
    required this.label,
    required this.expectedCents,
    required this.paidCents,
    required this.currency,
    required this.dueAt,
  });

  InstallmentFacts get facts => InstallmentFacts(
    expectedCents: expectedCents,
    paidCents: paidCents,
    dueAt: dueAt,
  );

  int get remainingCents => facts.remainingCents;

  @override
  List<Object?> get props => [
    chargeId,
    rank,
    label,
    expectedCents,
    paidCents,
    currency,
    dueAt,
  ];
}

/// Un frais de l'élève et ses tranches (D5), toujours dans une seule devise.
class AccountFee extends Equatable {
  /// Le frais (`fee_item_id`), sinon nature et devise.
  final String key;
  final String name;
  final String feeCode;
  final String currency;
  final List<AccountInstallment> installments;

  const AccountFee({
    required this.key,
    required this.name,
    required this.feeCode,
    required this.currency,
    required this.installments,
  });

  int get costCents => installments.fold(0, (s, i) => s + i.expectedCents);
  int get paidCents => installments.fold(
    0,
    (s, i) =>
        s + (i.paidCents > i.expectedCents ? i.expectedCents : i.paidCents),
  );
  int get remainingCents =>
      installments.fold(0, (s, i) => s + i.remainingCents);
  bool get settled => remainingCents == 0;

  /// 0 à 100, arrondi vers le bas : « 100 % » seulement soldé.
  int get percent => costCents == 0 ? 100 : paidCents * 100 ~/ costCents;

  @override
  List<Object?> get props => [key, name, feeCode, currency, installments];
}

/// Une ligne d'un reçu : le frais réglé, s'il l'est en entier, ce que ce
/// versement y a mis et le coût du frais (devise du frais).
class AccountAllocation extends Equatable {
  /// La clé du frais ([AccountFee.key]) ; `null` hors du compte lu.
  final String? feeKey;
  final String feeName;
  final bool settled;
  final Money? amount;
  final Money? total;

  const AccountAllocation({
    this.feeKey,
    required this.feeName,
    required this.settled,
    this.amount,
    this.total,
  });

  @override
  List<Object?> get props => [feeKey, feeName, settled, amount, total];
}

/// Un versement de l'élève (D6).
class AccountPayment extends Equatable {
  final String id;
  final String? receiptNumber;
  final DateTime paidAt;
  final MoneyBag amounts;
  final String? payerName;
  final String? collectedByName;
  final bool cancelled;
  final List<AccountAllocation> allocations;

  /// Mobile money au guichet (§2.5) : vrai, avec l'opérateur et la référence.
  final bool mobileMoney;
  final MobileMoneyOperator? operator;
  final String? externalReference;

  /// Le rendu de monnaie (§2.2 B), en francs.
  final List<Money> changeGiven;

  const AccountPayment({
    required this.id,
    required this.receiptNumber,
    required this.paidAt,
    required this.amounts,
    required this.payerName,
    required this.collectedByName,
    required this.cancelled,
    required this.allocations,
    this.mobileMoney = false,
    this.operator,
    this.externalReference,
    this.changeGiven = const [],
  });

  @override
  List<Object?> get props => [
    mobileMoney,
    operator,
    externalReference,
    changeGiven,
    id,
    receiptNumber,
    paidAt,
    amounts,
    payerName,
    collectedByName,
    cancelled,
    allocations,
  ];
}

/// Qui est l'élève du compte (bandeau D3).
class AccountStudent extends Equatable {
  final String studentId;
  final String lastName;
  final String surname;
  final String firstName;
  final String? matricule;

  /// Le niveau, que la spec appelle « classe » (« 1ère primaire »).
  final String? levelName;

  /// Le code du cycle : sa teinte (`cycleColorForCode`).
  final String? cycleCode;

  const AccountStudent({
    required this.studentId,
    required this.lastName,
    required this.surname,
    required this.firstName,
    required this.matricule,
    required this.levelName,
    required this.cycleCode,
  });

  @override
  List<Object?> get props => [
    studentId,
    lastName,
    surname,
    firstName,
    matricule,
    levelName,
    cycleCode,
  ];
}

/// Le compte d'un élève pour l'année : qui il est, son tuteur, ses frais,
/// ses versements.
class CashierAccount extends Equatable {
  final AccountStudent student;
  final String? guardianName;
  final String? guardianPhone;
  final List<AccountFee> fees;

  /// Du plus récent au plus ancien.
  final List<AccountPayment> payments;

  const CashierAccount({
    required this.student,
    required this.guardianName,
    required this.guardianPhone,
    required this.fees,
    required this.payments,
  });

  @override
  List<Object?> get props => [
    student,
    guardianName,
    guardianPhone,
    fees,
    payments,
  ];
}
