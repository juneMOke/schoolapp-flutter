import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/domain/rules/charge_cascade_allocation.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_conversion.dart';

/// La part d'une tranche dans ce que le frais reçoit.
class CollectShare {
  final AccountInstallment installment;

  /// Centimes imputés à la tranche ; 0 quand la cascade ne l'atteint pas.
  final int cents;

  const CollectShare(this.installment, this.cents);

  bool get settles => cents > 0 && cents >= installment.remainingCents;
  int get leftCents => installment.remainingCents - cents;
}

/// Ce qu'un frais coché donne : l'imputation (devise du frais), le perçu
/// (devise payée), l'arrondi et la monnaie rendue (francs).
class CollectOutcome {
  final CollectLine line;

  /// Centimes imputés au frais, dans sa devise.
  final int allocationCents;

  /// Centimes reçus, dans `line.payIn`.
  final int receivedCents;

  /// `roundingInCents` du perçu (centimes de francs), 0 sans conversion.
  final int roundingCdfCents;

  /// Monnaie rendue en francs (cas B), 0 sinon.
  final int changeCdfCents;

  /// Le taux du perçu : micro-unités (cas A) ou chaîne inverse (cas B).
  final int? rateMicros;
  final String? rateText;

  const CollectOutcome({
    required this.line,
    required this.allocationCents,
    required this.receivedCents,
    this.roundingCdfCents = 0,
    this.changeCdfCents = 0,
    this.rateMicros,
    this.rateText,
  });

  bool get settles => allocationCents >= line.remainingCents;

  /// La répartition sur les tranches ouvertes, la plus ancienne d'abord ;
  /// leur somme vaut [allocationCents].
  List<CollectShare> get shares {
    final cents = cascadeAllocation(
      amountInCents: allocationCents,
      remainingInCents: [for (final i in line.installments) i.remainingCents],
    );
    return [
      for (final (index, i) in line.installments.indexed)
        CollectShare(i, cents[index]),
    ];
  }

  /// Les tranches que ce versement touche.
  List<CollectShare> get touched => [
    for (final s in shares)
      if (s.cents > 0) s,
  ];
}

/// L'encaissement en cours : les frais cochés, ce qu'ils donnent, ce
/// qu'il faut recevoir et rendre — dollars et francs jamais additionnés
/// (A3). Calcul au centime du serveur (`CounterConversion`, vecteurs V2/V6).
class CollectPlan {
  final List<CollectOutcome> outcomes;

  /// Le taux USD → CDF du jour, en micro-unités ; `null` sans taux (la
  /// conversion est alors fermée).
  final int? rateMicros;

  const CollectPlan._(this.outcomes, this.rateMicros);

  factory CollectPlan.of(List<CollectLine> lines, int? rateMicros) =>
      CollectPlan._([
        for (final l in lines)
          if (l.checked) ?outcomeOf(l, rateMicros),
      ], rateMicros);

  bool get isEmpty => outcomes.isEmpty;

  /// « À recevoir », par devise payée.
  MoneyBag get toReceive => MoneyBag.of([
    for (final o in outcomes) Money(o.receivedCents, o.line.payIn),
  ]);

  /// « À rendre au parent », en francs.
  int get changeCdfCents => outcomes.fold(0, (s, o) => s + o.changeCdfCents);

  /// Ce que le versement règle, par devise de frais.
  MoneyBag get settled => MoneyBag.of([
    for (final o in outcomes) Money(o.allocationCents, o.line.feeCurrency),
  ]);

  /// Le calcul d'un frais coché ; `null` si rien n'est à imputer (zéro
  /// tapé) ou si la conversion demandée n'a pas de taux.
  static CollectOutcome? outcomeOf(CollectLine l, int? rateMicros) {
    final remaining = l.remainingCents;
    if (remaining <= 0) return null;
    if (!l.converted) {
      final v = (l.typedCents ?? remaining).clamp(0, remaining);
      return v == 0
          ? null
          : CollectOutcome(line: l, allocationCents: v, receivedCents: v);
    }
    if (rateMicros == null || rateMicros <= 0) return null;
    if (l.feeCurrency == CurrencyCode.usd) {
      // A : un frais en dollars, payé en francs.
      if (l.driver == CollectDriver.given && l.typedCents != null) {
        if (l.typedCents! <= 0) return null;
        final r = CounterConversion.francDeposit(
          l.typedCents!,
          remaining,
          rateMicros,
        );
        return CollectOutcome(
          line: l,
          allocationCents: r.allocationUsdCents,
          receivedCents: r.collectedCdfCents,
          roundingCdfCents: r.roundingCdfCents,
          rateMicros: rateMicros,
        );
      }
      final v = (l.typedCents ?? remaining).clamp(0, remaining);
      if (v == 0) return null;
      final r = CounterConversion.francsForDollars(v, rateMicros);
      return CollectOutcome(
        line: l,
        allocationCents: v,
        receivedCents: r.collectedCdfCents,
        roundingCdfCents: r.roundingCdfCents,
        rateMicros: rateMicros,
      );
    }
    // B bis : les dollars tendus, acompte au centime de franc.
    if (l.driver == CollectDriver.given && l.typedCents != null) {
      if (l.typedCents! <= 0) return null;
      final d = CounterConversion.dollarDeposit(
        l.typedCents!,
        remaining,
        rateMicros,
      );
      // Ni acompte ni B : la ligne ne compte pas, « Encaisser » est retenu.
      if (!d.fits) return null;
      if (!d.asB) {
        return d.allocationCdfCents <= 0
            ? null
            : CollectOutcome(
                line: l,
                allocationCents: d.allocationCdfCents,
                receivedCents: d.givenUsdCents,
                rateText: d.tenderRate,
              );
      }
    }
    // B : un frais en francs, payé en dollars ; le surplus se rend en francs.
    final v = l.driver == CollectDriver.given && l.typedCents != null
        ? remaining
        : (l.typedCents ?? remaining).clamp(0, remaining);
    if (v == 0) return null;
    final r = CounterConversion.dollarsForFrancs(v, rateMicros);
    return CollectOutcome(
      line: l,
      allocationCents: v,
      receivedCents: r.givenUsdCents,
      roundingCdfCents: r.roundingCdfCents,
      changeCdfCents: r.changeCdfCents,
      rateText: r.tenderRate,
    );
  }
}
