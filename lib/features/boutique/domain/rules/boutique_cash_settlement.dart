import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/counter_cash_rounding.dart';
import 'package:school_app_flutter/core/money/counter_conversion.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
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
/// francs, sans arrondi, ou en dollars entiers, la monnaie rendue en francs,
/// comme au guichet des frais.
class BoutiqueCashSettlement extends Equatable {
  final List<TenderDraft> tenders;

  /// La monnaie rendue en francs, en centimes, quand des prix en francs se
  /// paient en dollars au dollar entier.
  final int changeCdfCents;

  const BoutiqueCashSettlement(this.tenders, {this.changeCdfCents = 0});

  /// [dollarsInCents] : ce qui se règle en dollars, sur la part en dollars ; le
  /// reste passe en francs. `null` : tout en dollars.
  ///
  /// [francsInDollars] : les prix en francs se paient en dollars.
  ///
  /// Rend `null` quand il faut convertir sans taux connu.
  static BoutiqueCashSettlement? of({
    required MoneyBag due,
    required int? dollarsInCents,
    required ExchangeRate? usdToCdf,
    bool francsInDollars = false,
  }) {
    final tenders = <TenderDraft>[];
    final rate = (usdToCdf?.rateMicros ?? 0) > 0 ? usdToCdf : null;
    var change = 0;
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
        if (!francsInDollars || amount.currency != _cdf || cents == 0) {
          own(cents, amount.currency);
          continue;
        }
        if (rate == null) return null;
        final paid = CounterConversion.dollarsForFrancs(cents, rate.rateMicros);
        change = paid.changeCdfCents;
        tenders.add(
          TenderDraft(
            amountInCents: paid.givenUsdCents,
            currency: _usd,
            rateMicros: DecimalRate.tryParse(paid.tenderRate)!.roundedMicros,
            rateText: paid.tenderRate,
            pivotCurrency: _cdf,
            roundingInCents: paid.roundingCdfCents,
          ),
        );
        continue;
      }
      final dollars = (dollarsInCents ?? cents).clamp(0, cents);
      own(dollars, _usd);
      if (dollars == cents) continue;
      if (rate == null) return null;
      final exact = ExchangeRates.convertCents(cents - dollars, rate);
      final kept = CounterCashRounding.nearestCdfStep(exact);
      tenders.add(
        TenderDraft(
          amountInCents: kept,
          currency: _cdf,
          rateMicros: rate.rateMicros,
          pivotCurrency: _usd,
          roundingInCents: kept - exact,
        ),
      );
    }
    return BoutiqueCashSettlement(tenders, changeCdfCents: change);
  }

  @override
  List<Object?> get props => [
    changeCdfCents,
    for (final t in tenders)
      (
        t.amountInCents,
        t.currency,
        t.rateMicros,
        t.rateText,
        t.pivotCurrency,
        t.roundingInCents,
      ),
  ];
}
