import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

enum CashierCollectStatus { loading, ready, failure }

/// L'écriture : rien, en vol, faite (l'id du versement), refusée.
enum CollectSubmit { idle, writing, done, failed }

/// Qui paie (étape 2, R8, facultatif) : le nom imprimé sur le reçu.
class CollectPayer extends Equatable {
  final String lastName;
  final String? middleName;
  final String firstName;

  /// E.164 ; `null` pour un payeur connu dont on n'a jamais eu le numéro.
  final String? phone;

  /// Le lien avec l'élève (`payerRelationship`) : seulement pour un « Nouveau
  /// payeur » (contrat §2.3) — FATHER, MOTHER, UNCLE, GRANDPARENT, SIBLING,
  /// OTHER.
  final String? relationship;

  const CollectPayer({
    required this.lastName,
    this.middleName,
    required this.firstName,
    this.phone,
    this.relationship,
  });

  @override
  List<Object?> get props => [
    lastName,
    middleName,
    firstName,
    phone,
    relationship,
  ];
}

/// Les deux raisons de R7.
enum CollectBlock { nothingChecked, badAmount, refused, needReference }

/// Le moyen au guichet (R12 tranché par Q5 : espèces ou mobile money).
enum CollectMethod { cash, mobileMoney }

/// Ce que les cases cochées à l'ouverture reprennent (I4).
sealed class CollectPreset {
  const CollectPreset();
}

/// « Encaisser ces retards » : exactement les tranches échues non payées (A4).
class CollectLate extends CollectPreset {
  const CollectLate();
}

/// « Encaisser un paiement » : rien de coché.
class CollectNothing extends CollectPreset {
  const CollectNothing();
}

/// « Encaisser ce frais » : les tranches ouvertes d'un frais.
class CollectFee extends CollectPreset {
  final String feeKey;

  const CollectFee(this.feeKey);
}

class CashierCollectState extends Equatable {
  final CashierCollectStatus status;
  final CashierAccount? account;
  final List<CollectLine> lines;

  /// Le taux USD → CDF du jour, en micro-unités ; `null` sans taux.
  final int? rateMicros;
  final CollectPayer? payer;

  /// Le tuteur et ceux qui ont déjà payé pour l'élève (R8).
  final List<CollectPayer> knownPayers;
  final Failure? failure;
  final CollectSubmit submit;

  final CollectMethod method;

  /// Mobile money : l'opérateur et la référence (obligatoire, §2.5).
  final MobileMoneyOperator? operator;
  final String reference;

  /// Espèces : l'argent posé sur le comptoir, par devise. Purement local
  /// (§2.5, Q5) : il ne sert qu'à dire la monnaie à rendre.
  final Map<String, int> given;

  /// Ce que le tiroir verra (aperçu du guichet) ; `null` sans coche.
  final CollectCash? cash;

  /// Le refus de l'aperçu (règle du guichet), s'il y en a un.
  final Failure? cashFailure;
  final String? paymentId;
  final Failure? submitFailure;

  const CashierCollectState({
    this.status = CashierCollectStatus.loading,
    this.account,
    this.lines = const [],
    this.rateMicros,
    this.payer,
    this.knownPayers = const [],
    this.failure,
    this.submit = CollectSubmit.idle,
    this.method = CollectMethod.cash,
    this.operator,
    this.reference = '',
    this.given = const {},
    this.cash,
    this.cashFailure,
    this.paymentId,
    this.submitFailure,
  });

  CollectPlan get plan => CollectPlan.of(lines, rateMicros);

  /// Une saisie commencée : quitter demande confirmation (R11, A6) — sauf
  /// une fois encaissée.
  bool get started =>
      submit != CollectSubmit.done &&
      (lines.any((l) => l.checked) || payer != null);

  /// R7 : pourquoi « Encaisser » est retenu ; `null` s'il peut partir.
  CollectBlock? get block {
    if (!lines.any((l) => l.checked)) return CollectBlock.nothingChecked;
    final p = plan;
    final checked = lines.where((l) => l.checked).length;
    if (p.outcomes.length != checked) return CollectBlock.badAmount;
    if (cashFailure != null) return CollectBlock.refused;
    if (method == CollectMethod.mobileMoney && reference.trim().isEmpty) {
      return CollectBlock.needReference;
    }
    for (final l in lines.where((l) => l.checked)) {
      if ((l.typedCents ?? 0) > l.remainingCents && !l.converted) {
        return CollectBlock.badAmount;
      }
    }
    return null;
  }

  List<CollectLine> get dueLines => [
    for (final l in lines)
      if (l.due) l,
  ];
  List<CollectLine> get upcomingLines => [
    for (final l in lines)
      if (!l.due) l,
  ];

  CashierCollectState copyWith({
    CashierCollectStatus? status,
    CashierAccount? account,
    List<CollectLine>? lines,
    int? rateMicros,
    CollectPayer? payer,
    bool clearPayer = false,
    List<CollectPayer>? knownPayers,
    Failure? failure,
    CollectSubmit? submit,
    CollectMethod? method,
    MobileMoneyOperator? operator,
    String? reference,
    Map<String, int>? given,
    CollectCash? cash,
    bool clearCash = false,
    Failure? cashFailure,
    String? paymentId,
    Failure? submitFailure,
  }) => CashierCollectState(
    status: status ?? this.status,
    account: account ?? this.account,
    lines: lines ?? this.lines,
    rateMicros: rateMicros ?? this.rateMicros,
    payer: clearPayer ? null : payer ?? this.payer,
    knownPayers: knownPayers ?? this.knownPayers,
    failure: failure ?? this.failure,
    submit: submit ?? this.submit,
    method: method ?? this.method,
    operator: operator ?? this.operator,
    reference: reference ?? this.reference,
    given: given ?? this.given,
    cash: clearCash ? null : cash ?? this.cash,
    cashFailure: clearCash ? cashFailure : cashFailure ?? this.cashFailure,
    paymentId: paymentId ?? this.paymentId,
    submitFailure: submitFailure,
  );

  @override
  List<Object?> get props => [
    status,
    account,
    lines,
    rateMicros,
    payer,
    knownPayers,
    failure,
    submit,
    method,
    operator,
    reference,
    given,
    cash,
    cashFailure,
    paymentId,
    submitFailure,
  ];
}
