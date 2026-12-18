import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

/// Ce que l'agent a tapé pour une tranche convertie : la valeur à régler
/// (dans la devise du frais) ou ce que le parent donne (dans l'autre).
enum CollectDriver { value, given }

/// Une tranche ouverte de l'encaissement (R5, D-Encaisser) : cochée ou non,
/// payée dans quelle devise, et pour combien.
class CollectLine extends Equatable {
  final AccountFee fee;
  final AccountInstallment installment;

  /// Échue (le jour même compris) : rangée sous « À régler maintenant ».
  final bool due;
  final bool checked;

  /// La devise dans laquelle le parent paie ce frais.
  final String payIn;

  /// Ce qui a été tapé, en centimes : dans la devise du frais si [driver]
  /// vaut [CollectDriver.value], dans [payIn] sinon. `null` = « Tout ».
  final int? typedCents;
  final CollectDriver driver;

  const CollectLine({
    required this.fee,
    required this.installment,
    required this.due,
    this.checked = false,
    required this.payIn,
    this.typedCents,
    this.driver = CollectDriver.value,
  });

  String get feeCurrency => installment.currency;
  bool get converted => payIn != feeCurrency;
  int get remainingCents => installment.remainingCents;

  CollectLine copyWith({
    bool? checked,
    String? payIn,
    int? typedCents,
    bool clearTyped = false,
    CollectDriver? driver,
  }) => CollectLine(
    fee: fee,
    installment: installment,
    due: due,
    checked: checked ?? this.checked,
    payIn: payIn ?? this.payIn,
    typedCents: clearTyped ? null : typedCents ?? this.typedCents,
    driver: driver ?? this.driver,
  );

  @override
  List<Object?> get props => [
    installment.chargeId,
    due,
    checked,
    payIn,
    typedCents,
    driver,
  ];
}
