import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';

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

  /// Le payeur d'un versement déjà écrit ; `null` s'il n'en nommait pas.
  static CollectPayer? of(PaymentCorrectionOrigin origin) {
    String? text(String? raw) =>
        (raw == null || raw.trim().isEmpty) ? null : raw.trim();
    final last = text(origin.payerLastName);
    final first = text(origin.payerFirstName);
    if (last == null && first == null) return null;
    return CollectPayer(
      lastName: last ?? '',
      middleName: text(origin.payerMiddleName),
      firstName: first ?? '',
      phone: text(origin.payerPhoneNumber),
    );
  }

  @override
  List<Object?> get props => [
    lastName,
    middleName,
    firstName,
    phone,
    relationship,
  ];
}

/// Pourquoi « Encaisser » est retenu (R7).
enum CollectBlock {
  nothingChecked,
  badAmount,
  refused,

  /// Correction : le bon élève reste à choisir.
  chooseStudent,

  /// Correction : rien n'est changé, « Annuler » serait le bon geste.
  unchanged,
}

/// Ce que les cases cochées à l'ouverture reprennent (I4).
sealed class CollectPreset {
  const CollectPreset();
}

/// « Encaisser ces retards » : exactement la part échue non payée (A4).
class CollectLate extends CollectPreset {
  const CollectLate();
}

/// « Encaisser un paiement » : rien de coché.
class CollectNothing extends CollectPreset {
  const CollectNothing();
}

/// « Encaisser ce frais » : tout le reste d'un frais.
class CollectFee extends CollectPreset {
  final String feeKey;

  const CollectFee(this.feeKey);
}

/// « Corriger » (tableau de bord, R11) : ce versement, à ressaisir.
class CollectReplacing extends CollectPreset {
  final String paymentId;
  final PaymentCorrectionReason reason;
  final String? detail;

  const CollectReplacing({
    required this.paymentId,
    required this.reason,
    this.detail,
  });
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

  /// L'argent posé sur le comptoir, par devise. Purement local (Q5) : il ne
  /// sert qu'à dire la monnaie à rendre. Le guichet est en espèces seulement
  /// (arbitrage du 18/12 : pas de mobile money au guichet).
  final Map<String, int> given;

  /// Ce que le tiroir verra (aperçu du guichet) ; `null` sans coche.
  final CollectCash? cash;

  /// Le refus de l'aperçu (règle du guichet), s'il y en a un.
  final Failure? cashFailure;
  final String? paymentId;
  final Failure? submitFailure;

  /// Le versement qu'on corrige ; `null` pour un encaissement.
  final CollectCorrection? correction;

  const CashierCollectState({
    this.status = CashierCollectStatus.loading,
    this.account,
    this.lines = const [],
    this.rateMicros,
    this.payer,
    this.knownPayers = const [],
    this.failure,
    this.submit = CollectSubmit.idle,
    this.given = const {},
    this.cash,
    this.cashFailure,
    this.paymentId,
    this.submitFailure,
    this.correction,
  });

  CollectPlan get plan => CollectPlan.of(lines, rateMicros);

  /// Une saisie commencée : quitter demande confirmation (R11, A6) — sauf
  /// une fois encaissée.
  ///
  /// Une correction s'ouvre déjà remplie : elle ne commence qu'à la première
  /// chose changée.
  bool get started =>
      submit != CollectSubmit.done &&
      (correction != null
          ? !_unchanged
          : lines.any((l) => l.checked) || payer != null);

  bool get _unchanged {
    final c = correction;
    return c != null && c.sameMoney(plan) && payer == CollectPayer.of(c.origin);
  }

  /// R7 : pourquoi « Encaisser » est retenu ; `null` s'il peut partir.
  CollectBlock? get block {
    if (correction?.needsStudent ?? false) return CollectBlock.chooseStudent;
    if (!lines.any((l) => l.checked)) return CollectBlock.nothingChecked;
    final p = plan;
    final checked = lines.where((l) => l.checked).length;
    if (p.outcomes.length != checked) return CollectBlock.badAmount;
    if (cashFailure != null) return CollectBlock.refused;
    for (final l in lines.where((l) => l.checked)) {
      if ((l.typedCents ?? 0) > l.remainingCents && !l.converted) {
        return CollectBlock.badAmount;
      }
    }
    return _unchanged ? CollectBlock.unchanged : null;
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
    Map<String, int>? given,
    CollectCash? cash,
    bool clearCash = false,
    Failure? cashFailure,
    String? paymentId,
    Failure? submitFailure,
    CollectCorrection? correction,
  }) => CashierCollectState(
    status: status ?? this.status,
    account: account ?? this.account,
    lines: lines ?? this.lines,
    rateMicros: rateMicros ?? this.rateMicros,
    payer: clearPayer ? null : payer ?? this.payer,
    knownPayers: knownPayers ?? this.knownPayers,
    failure: failure ?? this.failure,
    submit: submit ?? this.submit,
    given: given ?? this.given,
    cash: clearCash ? cash : cash ?? this.cash,
    cashFailure: clearCash ? cashFailure : cashFailure ?? this.cashFailure,
    paymentId: paymentId ?? this.paymentId,
    submitFailure: submitFailure,
    correction: correction ?? this.correction,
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
    given,
    cash,
    cashFailure,
    paymentId,
    submitFailure,
    correction,
  ];
}
