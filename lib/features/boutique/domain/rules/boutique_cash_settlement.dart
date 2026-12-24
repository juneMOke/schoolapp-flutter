import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/counter_cash_rounding.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';

const String _usd = 'USD';
const String _cdf = 'CDF';

/// Ce qui entre dans le tiroir pour un panier, en espèces.
///
/// La part en dollars se règle en dollars, en francs, ou des deux façons. Ce qui
/// s'en paie en francs s'arrondit une seule fois, au 500 FC le plus proche,
/// égalité au-dessus. Un article tarifé en francs se paie en
/// francs, sans arrondi.
class BoutiqueCashSettlement extends Equatable {
  final List<TenderDraft> tenders;

  const BoutiqueCashSettlement(this.tenders);

  /// [dollarsInCents] : ce qui se règle en dollars, sur la part en dollars ; le
  /// reste passe en francs. `null` : tout en dollars.
  ///
  /// Rend `null` quand des francs sont à convertir sans taux connu.
  static BoutiqueCashSettlement? of({
    required MoneyBag due,
    required int? dollarsInCents,
    required ExchangeRate? usdToCdf,
  }) {
    final tenders = <TenderDraft>[];
    void own(int cents, String currency) {
      if (cents == 0) return;
      tenders.add(
        TenderDraft(
          amountInCents: cents,
          currency: currency,
          pivotCurrency: currency,
        ),
      );
    }

    for (final amount in due.entries) {
      final cents = amount.amountInCents;
      if (amount.currency != _usd) {
        own(cents, amount.currency);
        continue;
      }
      final dollars = (dollarsInCents ?? cents).clamp(0, cents);
      own(dollars, _usd);
      if (dollars == cents) continue;
      if (usdToCdf == null || usdToCdf.rateMicros <= 0) return null;
      final exact = ExchangeRates.convertCents(cents - dollars, usdToCdf);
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
