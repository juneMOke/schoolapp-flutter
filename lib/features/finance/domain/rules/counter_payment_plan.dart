import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Ce que porte le montant d'une ligne cochée au guichet.
enum CounterAmountKind {
  /// Le montant **à imputer**, dans la devise du frais : « régler ces 33 $ »,
  /// quelle que soit la devise donnée. Converti par la règle A (frais en $
  /// réglé en FC : perçu arrondi au 500 FC) ou B (frais en FC réglé en $ :
  /// dollar entier supérieur, monnaie rendue en francs).
  allocated,

  /// Le montant **versé**, dans la devise payée : « le parent donne
  /// 100 000 FC ». Imputé au centime de dollar, borné au reste (règle
  /// A bis) ; un versé qui couvre tout le reste retombe sur la règle A.
  /// Dans la devise du frais, il est imputé tel quel, borné au reste.
  /// Non offert pour un frais en francs réglé en dollars (hors contrat).
  tendered,
}

/// Une tranche d'un frais coché : ce que la cascade peut y imputer.
class CounterInstallment {
  final String? studentChargeId;
  final String? feeTariffId;
  final String label;
  final int remainingInCents;

  const CounterInstallment({
    this.studentChargeId,
    this.feeTariffId,
    required this.label,
    required this.remainingInCents,
  });
}

/// Une ligne « frais coché » de l'écran d'encaissement v2.
class CounterFeeLine {
  /// La créance (tranche) visée ; `null` pour une créance pas encore
  /// matérialisée.
  final String? studentChargeId;

  /// La ligne de grille, de meilleure autorité que [studentChargeId] sur le
  /// chemin de synchro (cf. `AllocationDraft.feeTariffId`).
  final String? feeTariffId;
  final String feeCode;

  /// Le libellé de la tranche, figé sur le reçu.
  final String label;

  /// La devise du frais (de la créance).
  final String feeCurrency;

  /// Le montant, en centimes de la devise que dit [amountKind].
  final int amountInCents;
  final CounterAmountKind amountKind;

  /// La devise dans laquelle le parent règle cette ligne.
  final String paidCurrency;

  /// Le taux du jour USD → CDF (francs pour un dollar), en micro-unités
  /// (`2 850` = `2850000000`). Lu seulement quand [paidCurrency] diffère de
  /// [feeCurrency] ; le même pour toutes les lignes d'un versement.
  final int rateMicros;

  /// Le reste du frais, dans sa devise : la borne d'un montant
  /// versé ([CounterAmountKind.tendered]).
  final int remainingInCents;

  /// Les tranches ouvertes du frais, la plus ancienne d'abord. Le montant est
  /// converti **une seule fois**, pour le frais entier, puis imputé en cascade
  /// sur elles. Vide : la seule créance [studentChargeId].
  final List<CounterInstallment> installments;

  const CounterFeeLine({
    this.studentChargeId,
    this.feeTariffId,
    required this.feeCode,
    required this.label,
    required this.feeCurrency,
    required this.amountInCents,
    this.amountKind = CounterAmountKind.allocated,
    required this.paidCurrency,
    this.rateMicros = 0,
    required this.remainingInCents,
    this.installments = const [],
  });
}

/// Un encaissement du guichet v2, tel que l'écran le décrit.
class CounterPaymentRequest {
  final String studentId;
  final String academicYearId;

  /// L'heure métier, ISO-8601.
  final String paidAt;

  /// [PaymentMethod.cash] ou [PaymentMethod.mobileMoney] au guichet v2.
  final PaymentMethod method;
  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;
  final String? payerPhoneNumber;

  /// Pour un « nouveau payeur » seulement (§2.3).
  final PayerRelationship? payerRelationship;

  /// Mobile money : l'opérateur (facultatif) et la référence (obligatoire).
  final MobileMoneyOperator? mobileMoneyOperator;
  final String? externalReference;

  /// Les frais cochés, dans l'ordre de l'écran.
  final List<CounterFeeLine> lines;

  const CounterPaymentRequest({
    required this.studentId,
    required this.academicYearId,
    required this.paidAt,
    this.method = PaymentMethod.cash,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.payerRelationship,
    this.mobileMoneyOperator,
    this.externalReference,
    required this.lines,
  });
}

/// Le versement composé, prêt à écrire, et ce que l'écran en montre.
class CounterPaymentPlan {
  /// Le brouillon que `RecordPaymentUseCase` écrit.
  final RecordPaymentDraft draft;

  /// Ce que le parent remet, par devise (somme des lignes de perçu) — en
  /// règle A, le perçu arrondi au 500 FC ; en règle B, les dollars entiers.
  final List<Money> collected;

  /// La monnaie à rendre en francs (règle B), `null` sans rendu.
  final Money? changeGiven;

  const CounterPaymentPlan({
    required this.draft,
    required this.collected,
    this.changeGiven,
  });
}
