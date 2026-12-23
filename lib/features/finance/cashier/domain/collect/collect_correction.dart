import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';

/// « Corriger » un versement dans l'Encaissement (tableau de bord R11, A7) :
/// l'origine, encore en vigueur, et ce qui est faux.
///
/// Rien n'est annulé tant que le remplaçant n'est pas confirmé : l'annulation
/// et le remplacement partent en un seul geste (contrat §3.4).
class CollectCorrection extends Equatable {
  final PaymentCorrectionOrigin origin;
  final PaymentCorrectionReason reason;
  final String? detail;

  /// Le nom de l'élève d'origine, pour dire d'où le versement part.
  final AccountStudent student;

  /// Ce que l'origine a mis sur chaque frais, et dans quelle devise le tiroir
  /// l'a reçu.
  final Map<String, ({int cents, String payIn})> byFee;

  /// L'élève retenu à la place de celui d'origine (« Mauvais élève »).
  final PaymentCorrectionTarget? target;

  const CollectCorrection({
    required this.origin,
    required this.reason,
    required this.student,
    this.detail,
    this.byFee = const {},
    this.target,
  });

  /// L'instant de l'origine : le remplaçant le garde, l'argent est entré ce
  /// jour-là.
  DateTime get paidAt => DateTime.parse(origin.paidAt);

  /// Le versement est au mauvais élève et le bon n'est pas encore choisi.
  bool get needsStudent =>
      reason == PaymentCorrectionReason.wrongStudent && target == null;

  /// Ce que l'origine avait fait entrer, par devise de caisse ; à défaut de
  /// perçu (versements anciens), ce qu'elle imputait.
  MoneyBag get amounts => origin.tenders.isNotEmpty
      ? MoneyBag.of([
          for (final t in origin.tenders)
            Money.parse(t.amountInCents, t.currency),
        ])
      : MoneyBag.of([
          for (final a in origin.allocations)
            Money.parse(a.amountInCents, a.currency),
        ]);

  CollectCorrection withTarget(PaymentCorrectionTarget? target) =>
      CollectCorrection(
        origin: origin,
        reason: reason,
        detail: detail,
        student: student,
        byFee: byFee,
        target: target,
      );

  /// Lit ce que l'origine a réglé, frais par frais, sur le [account] de son
  /// élève.
  static Map<String, ({int cents, String payIn})> feesOf(
    PaymentCorrectionOrigin origin,
    CashierAccount account,
  ) {
    final byCharge = origin.centsByCharge;
    final byFee = <String, ({int cents, String payIn})>{};
    for (final fee in account.fees) {
      final cents = fee.installments.fold(
        0,
        (sum, i) => sum + (byCharge[i.chargeId] ?? 0),
      );
      if (cents <= 0) continue;
      byFee[fee.key] = (
        cents: cents,
        payIn:
            origin.tenderCurrencyByChargeCurrency[fee.currency] ?? fee.currency,
      );
    }
    return byFee;
  }

  /// Le compte **sans** ce versement : ses tranches se rouvrent, puisqu'il
  /// sera annulé.
  CashierAccount reopen(CashierAccount account) {
    final byCharge = origin.centsByCharge;
    return account.withFees([
      for (final fee in account.fees)
        fee.withInstallments([
          for (final i in fee.installments)
            i.lessPaid(byCharge[i.chargeId] ?? 0),
        ]),
    ]);
  }

  /// Les frais de l'origine déjà cochés, à leur montant et dans leur devise.
  /// Vers un autre élève, les mêmes frais, bornés à ce qu'il lui reste.
  /// Sans taux ce jour-là ([canConvert] faux), chaque frais se paie dans sa
  /// devise.
  List<CollectLine> prefill(
    List<CollectLine> lines, {
    required bool canConvert,
  }) => [
    for (final l in lines)
      if (byFee[l.key] case final paid?)
        l.copyWith(
          checked: true,
          payIn: canConvert ? paid.payIn : l.feeCurrency,
          clearTyped: true,
          typedCents: paid.cents < l.remainingCents ? paid.cents : null,
        )
      else
        l,
  ];

  /// Le remplaçant dirait la même chose que l'origine : mêmes tranches, mêmes
  /// montants, même devise. Le payeur se juge à part.
  bool sameMoney(CollectPlan plan) {
    if (target != null) return false;
    final cents = <String, int>{
      for (final o in plan.outcomes)
        for (final s in o.touched) s.installment.chargeId: s.cents,
    };
    final before = origin.centsByCharge;
    if (cents.length != before.length) return false;
    if (before.entries.any((e) => cents[e.key] != e.value)) return false;
    return plan.outcomes.every((o) => byFee[o.line.key]?.payIn == o.line.payIn);
  }

  @override
  List<Object?> get props => [origin, reason, detail, student, byFee, target];
}
