import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/counter_cash_rounding.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';

const String _usd = 'USD';
const String _cdf = 'CDF';

/// Ce qui entre dans le tiroir pour un panier, en espèces.
///
/// La part en dollars payée en francs s'arrondit une seule fois, au 500 FC le
/// plus proche, égalité au-dessus. Un article tarifé en francs se paie en
/// francs, sans arrondi.
class BoutiqueCashSettlement extends Equatable {
  final List<TenderDraft> tenders;

  const BoutiqueCashSettlement(this.tenders);

  /// `null` : le panier contient des dollars à régler en francs, et aucun taux
  /// n'est connu.
  static BoutiqueCashSettlement? of({
    required MoneyBag due,
    required bool payInFrancs,
    required ExchangeRate? usdToCdf,
  }) {
    final tenders = <TenderDraft>[];
    for (final amount in due.entries) {
      if (amount.amountInCents == 0) continue;
      if (!payInFrancs || amount.currency != _usd) {
        tenders.add(
          TenderDraft(
            amountInCents: amount.amountInCents,
            currency: amount.currency,
            pivotCurrency: amount.currency,
          ),
        );
        continue;
      }
      if (usdToCdf == null || usdToCdf.rateMicros <= 0) return null;
      final exact = ExchangeRates.convertCents(amount.amountInCents, usdToCdf);
      final kept = CounterCashRounding.nearestCdfStep(exact);
      tenders.add(
        TenderDraft(
          amountInCents: kept,
          currency: _cdf,
          rateMicros: usdToCdf.rateMicros,
          pivotCurrency: _usd,
          roundingInCents: kept - exact,
        ),
      );
    }
    return BoutiqueCashSettlement(tenders);
  }

  @override
  List<Object?> get props => [
    for (final t in tenders)
      (
        t.amountInCents,
        t.currency,
        t.rateMicros,
        t.pivotCurrency,
        t.roundingInCents,
      ),
  ];
}
