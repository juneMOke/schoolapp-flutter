import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';

/// Les refus du guichet v2, tels que le serveur les nomme dans le
/// `detailCode` d'un 422 (`CashDeskConversion`, `Encaissements`,
/// `PaymentIngestService`).
enum CounterRefusal {
  /// Le perçu converti, moins le rendu et l'arrondi, n'éteint pas le dû.
  tenderSumMismatch('TENDER_SUM_MISMATCH'),

  /// Un arrondi au-delà de 250 FC, ou sur une ligne qui ne convertit pas en
  /// francs.
  tenderRoundingOutOfRange('TENDER_ROUNDING_OUT_OF_RANGE'),

  /// Un rendu ailleurs qu'en francs, ou sans ligne convertie en francs.
  changeGivenNotAllowed('CHANGE_GIVEN_NOT_ALLOWED'),

  /// Un mobile money converti, arrondi ou avec rendu.
  mobileMoneyConversionNotAllowed('MOBILE_MONEY_CONVERSION_NOT_ALLOWED'),

  /// Un mobile money sans la référence de l'opérateur.
  mobileMoneyReferenceRequired('MOBILE_MONEY_REFERENCE_REQUIRED'),

  /// Une ligne de perçu contre une devise qu'aucune imputation ne solde.
  unknownTenderPivot('UNKNOWN_TENDER_PIVOT'),

  /// Un taux nul, négatif, ou différent de 1 entre deux devises identiques.
  invalidExchangeRate('INVALID_EXCHANGE_RATE');

  const CounterRefusal(this.code);

  /// La valeur de fil (`detailCode`).
  final String code;

  /// Le refus portant [code], `null` s'il n'est pas l'un des nôtres.
  static CounterRefusal? fromCode(String? code) {
    for (final refusal in values) {
      if (refusal.code == code) return refusal;
    }
    return null;
  }
}

/// Un versement que le serveur refuserait : rien n'est écrit. L'écran le
/// reconnaît par son type et dit [refusal] (`counterRefusalLabel`).
class CounterRefusalFailure extends ValidationFailure {
  final CounterRefusal refusal;

  const CounterRefusalFailure(this.refusal) : super('Counter payment refused');

  @override
  List<Object?> get props => [message, refusal];
}

/// Le contrôle du guichet v2 **avant écriture** : le même verdict que le
/// serveur (`CashDeskConversion.resolve`), au centime, sur les vecteurs
/// `finance/v2/cash-conversion-vectors.json` (`reconciliation`).
///
/// Ne remplace pas `TenderComposition.check` : un versement d'avant la v2
/// (sans arrondi, sans rendu, sans taux exact, hors mobile money) reste jugé
/// par lui, et garde donc son verdict.
abstract final class CounterReconciliation {
  /// La borne de l'arrondi déclaré d'une ligne : 250 FC.
  static const int maxRoundingInCents = 25000;

  static const String _francs = CurrencyCode.cdf;
  static const String _mobileMoney = 'MOBILE_MONEY';

  /// `null` si le serveur accepterait ; le refus qu'il opposerait sinon, dans
  /// le même ordre que lui.
  ///
  /// [externalReference] n'est jugé que si [checkReference] : les vecteurs
  /// partagés n'en portent pas.
  static CounterRefusal? verdict({
    required String? method,
    required Iterable<Money> allocations,
    required Iterable<TenderDraft> tenders,
    Iterable<Money> changeGiven = const [],
    String? externalReference,
    bool checkReference = true,
  }) {
    final mobileMoney = (method ?? '').toUpperCase() == _mobileMoney;
    if (checkReference &&
        mobileMoney &&
        (externalReference == null || externalReference.trim().isEmpty)) {
      return CounterRefusal.mobileMoneyReferenceRequired;
    }

    final declared = tenders.toList();
    final change = changeGiven.toList();
    if (mobileMoney && _isConverted(declared, change)) {
      return CounterRefusal.mobileMoneyConversionNotAllowed;
    }

    final due = <String, int>{};
    for (final allocation in allocations) {
      final currency = CurrencyCode.normalize(allocation.currency);
      due[currency] = (due[currency] ?? 0) + allocation.amountInCents;
    }

    final lines =
        <({int amount, String received, String pivot, DecimalRate rate})>[];
    final convertedIntoFrancs = <String>{};
    for (final tender in declared) {
      final received = CurrencyCode.normalize(tender.currency);
      final pivot = CurrencyCode.normalize(tender.pivotCurrency);
      final rounding = tender.roundingInCents;
      if (rounding.abs() > maxRoundingInCents) {
        return CounterRefusal.tenderRoundingOutOfRange;
      }
      var amount = tender.amountInCents;
      if (received != pivot && received == _francs) {
        // A, A bis : l'arrondi est en francs reçus ; l'exact se convertit.
        amount -= rounding;
        if (amount <= 0) return CounterRefusal.tenderRoundingOutOfRange;
      } else if (received != pivot && pivot == _francs) {
        // B : l'arrondi pèse sur le dû en francs, comme le rendu.
        if (due.containsKey(pivot)) due[pivot] = due[pivot]! + rounding;
        convertedIntoFrancs.add(pivot);
      } else if (rounding != 0) {
        return CounterRefusal.tenderRoundingOutOfRange;
      }
      lines.add((
        amount: amount,
        received: received,
        pivot: pivot,
        rate: tender.exactRate,
      ));
    }

    for (final money in change) {
      final currency = CurrencyCode.normalize(money.currency);
      if (money.amountInCents <= 0 ||
          currency != _francs ||
          !convertedIntoFrancs.contains(currency)) {
        return CounterRefusal.changeGivenNotAllowed;
      }
      if (due.containsKey(currency)) {
        due[currency] = due[currency]! + money.amountInCents;
      }
    }

    // Sans déclaration, le serveur écrit l'identité : rien à rapprocher.
    if (lines.isEmpty) return null;

    final received = <String, int>{};
    final tolerance = <String, int>{};
    for (final line in lines) {
      if (!line.rate.isPositive ||
          (line.received == line.pivot && line.rate.toDecimalString() != '1')) {
        return CounterRefusal.invalidExchangeRate;
      }
      if (!due.containsKey(line.pivot)) {
        return CounterRefusal.unknownTenderPivot;
      }
      received[line.pivot] =
          (received[line.pivot] ?? 0) + line.rate.toPivot(line.amount);
      final unit = line.rate.toPivot(
        MoneyFormat.displayUnitInCents(line.received),
      );
      tolerance[line.pivot] =
          (tolerance[line.pivot] ?? 0) + (unit < 1 ? 1 : unit);
    }

    for (final entry in due.entries) {
      final gap = ((received[entry.key] ?? 0) - entry.value).abs();
      if (gap > (tolerance[entry.key] ?? 0)) {
        return CounterRefusal.tenderSumMismatch;
      }
    }
    return null;
  }

  /// Un mobile money se fait dans la devise de la tranche, au taux 1, sans
  /// rendu ni arrondi (contrat §2.5, avenant A4).
  static bool _isConverted(List<TenderDraft> tenders, List<Money> change) =>
      change.isNotEmpty ||
      tenders.any(
        (tender) =>
            tender.roundingInCents != 0 ||
            CurrencyCode.normalize(tender.pivotCurrency) !=
                CurrencyCode.normalize(tender.currency),
      );
}
