import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Une tranche (ou l'échéance unique) d'un frais de l'élève : une créance.
class AccountInstallment extends Equatable {
  final String chargeId;

  /// Rang dans le frais (1, 2, 3), `null` avant le palier v204 : l'ordre des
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

/// Une ligne d'un reçu : le frais réglé et s'il l'est en entier.
class AccountAllocation extends Equatable {
  final String feeName;
  final bool settled;

  const AccountAllocation({required this.feeName, required this.settled});

  @override
  List<Object?> get props => [feeName, settled];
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

  const AccountPayment({
    required this.id,
    required this.receiptNumber,
    required this.paidAt,
    required this.amounts,
    required this.payerName,
    required this.collectedByName,
    required this.cancelled,
    required this.allocations,
  });

  @override
  List<Object?> get props => [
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

/// Le compte d'un élève pour l'année : son tuteur, ses frais, ses versements.
class CashierAccount extends Equatable {
  final String? guardianName;
  final String? guardianPhone;
  final List<AccountFee> fees;

  /// Du plus récent au plus ancien.
  final List<AccountPayment> payments;

  const CashierAccount({
    required this.guardianName,
    required this.guardianPhone,
    required this.fees,
    required this.payments,
  });

  @override
  List<Object?> get props => [guardianName, guardianPhone, fees, payments];
}
