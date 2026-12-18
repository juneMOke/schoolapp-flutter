import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_cash_rounding.dart';

/// Un frais en dollars réglé en francs (cas A et A bis).
class FrancsForDollars {
  /// Ce que le versement impute au frais, en centimes de dollar.
  final int allocationUsdCents;

  /// Le perçu en francs (centimes) : la ligne du tender.
  final int collectedCdfCents;

  /// `roundingInCents` du tender, toujours en centimes de francs.
  final int roundingCdfCents;

  /// La tranche est soldée.
  final bool settles;

  const FrancsForDollars({
    required this.allocationUsdCents,
    required this.collectedCdfCents,
    required this.roundingCdfCents,
    required this.settles,
  });
}

/// Un frais en francs réglé en dollars (cas B).
class DollarsForFrancs {
  /// Les dollars à recevoir : le dollar entier supérieur.
  final int givenUsdCents;

  /// La monnaie rendue en francs, au pas de 500 FC (`changeGiven`).
  final int changeCdfCents;

  /// `roundingInCents` : rendu exact − rendu, en centimes de francs.
  final int roundingCdfCents;

  /// Le taux du tender : dollars pour un franc, 12 décimales (A2).
  final String tenderRate;

  const DollarsForFrancs({
    required this.givenUsdCents,
    required this.changeCdfCents,
    required this.roundingCdfCents,
    required this.tenderRate,
  });
}

/// B bis : un acompte en dollars sur un frais en francs (arbitrage du
/// 18/12). Les dollars tendus sont imputés au centime de franc, bornés au
/// reste ; sans rendu ni arrondi.
class DollarDeposit {
  /// Ce que le versement impute au frais, en centimes de francs.
  final int allocationCdfCents;

  /// Le perçu en dollars : la ligne du tender.
  final int givenUsdCents;

  /// Le taux du tender : dollars pour un franc, 12 décimales (A2).
  final String tenderRate;

  /// La tranche est soldée.
  final bool settles;

  /// Les dollars couvrent le dollar entier de B : c'est B, avec son rendu
  /// (et non un acompte qui solde à un centime près).
  final bool asB;

  /// Faux entre le reste exact et le dollar entier de B (29,83 \$ < x <
  /// 30 \$ pour 85 000 FC) : ni acompte ni B, le serveur refuserait
  /// (`TENDER_SUM_MISMATCH`). La saisie est retenue.
  final bool fits;

  const DollarDeposit({
    required this.allocationCdfCents,
    required this.givenUsdCents,
    required this.tenderRate,
    required this.settles,
    this.asB = false,
    this.fits = true,
  });
}

/// Le calcul du guichet v2 entre dollars et francs (R6, contrat §2.2, A1-A3),
/// au centime près comme le serveur : mêmes vecteurs
/// (`finance/v2/cash-conversion-vectors.json`). Entiers seulement : le taux
/// est lu en micro-unités ([ExchangeRate.rateMicros]).
abstract final class CounterConversion {
  static final _scale = BigInt.from(ExchangeRate.scale);
  static final _step = BigInt.from(CounterCashRounding.cdfStepCents);

  /// `a / b` au plus proche, l'égalité au-dessus (a, b > 0).
  static BigInt _halfUp(BigInt a, BigInt b) =>
      (a * BigInt.two + b) ~/ (b * BigInt.two);

  /// Le pas de 500 FC le plus proche d'une valeur `a / b`, l'égalité
  /// au-dessus, sans arrondir la valeur d'abord.
  static int _stepOf(BigInt a, BigInt b) =>
      ((a + _step ~/ BigInt.two * b) ~/ (_step * b) * _step).toInt();

  /// A : [usdCents] dus, réglés en francs au taux USD → CDF [rateMicros].
  static FrancsForDollars francsForDollars(int usdCents, int rateMicros) {
    final raw = BigInt.from(usdCents) * BigInt.from(rateMicros);
    final exact = _halfUp(raw, _scale).toInt();
    final collected = _stepOf(raw, _scale);
    return FrancsForDollars(
      allocationUsdCents: usdCents,
      collectedCdfCents: collected,
      roundingCdfCents: collected - exact,
      settles: true,
    );
  }

  /// A bis : un acompte de [francsCents] sur [remainingUsdCents] dus. S'il
  /// couvre le perçu de A pour tout le reste, c'est A (l'excédent se rend sur
  /// place) ; sinon l'imputation est au centime de dollar, bornée au reste.
  static FrancsForDollars francDeposit(
    int francsCents,
    int remainingUsdCents,
    int rateMicros,
  ) {
    final whole = francsForDollars(remainingUsdCents, rateMicros);
    if (francsCents >= whole.collectedCdfCents) return whole;
    final rate = BigInt.from(rateMicros);
    var allocation = _halfUp(BigInt.from(francsCents) * _scale, rate).toInt();
    if (allocation > remainingUsdCents) allocation = remainingUsdCents;
    final valued = _halfUp(BigInt.from(allocation) * rate, _scale).toInt();
    return FrancsForDollars(
      allocationUsdCents: allocation,
      collectedCdfCents: francsCents,
      roundingCdfCents: francsCents - valued,
      settles: allocation >= remainingUsdCents,
    );
  }

  /// B bis : [givenUsdCents] tendus sur [remainingCdfCents] dus. S'ils
  /// couvrent le dollar entier de B pour tout le reste, c'est B (rendu en
  /// francs, l'excédent de dollars se rend sur place) ; sinon l'imputation
  /// est la valeur exacte des dollars au taux du tender, bornée au reste —
  /// la conversion que le serveur refait (`versPivot`).
  static DollarDeposit dollarDeposit(
    int givenUsdCents,
    int remainingCdfCents,
    int rateMicros,
  ) {
    final whole = dollarsForFrancs(remainingCdfCents, rateMicros);
    final rate = inverseRate(rateMicros);
    if (givenUsdCents >= whole.givenUsdCents) {
      return DollarDeposit(
        allocationCdfCents: remainingCdfCents,
        givenUsdCents: whole.givenUsdCents,
        tenderRate: rate,
        settles: true,
        asB: true,
      );
    }
    // Un acompte n'existe que si la valeur des dollars tient dans le reste ;
    // l'écart d'un centime de dollar (la tolérance du serveur) est borné.
    final valued = DecimalRate.tryParse(rate)!.toPivot(givenUsdCents);
    final tolerance = DecimalRate.tryParse(rate)!.toPivot(1);
    final allocation = valued > remainingCdfCents ? remainingCdfCents : valued;
    return DollarDeposit(
      allocationCdfCents: allocation,
      givenUsdCents: givenUsdCents,
      tenderRate: rate,
      settles: allocation >= remainingCdfCents,
      fits: valued - remainingCdfCents <= tolerance,
    );
  }

  /// B : [dueCdfCents] dus, réglés en dollars ; le surplus se rend en
  /// francs au pas de 500 FC.
  static DollarsForFrancs dollarsForFrancs(int dueCdfCents, int rateMicros) {
    final rate = BigInt.from(rateMicros);
    final due = BigInt.from(dueCdfCents);
    // Le dollar entier supérieur de dû / taux.
    final dollarDen = rate * BigInt.from(CounterCashRounding.usdStepCents);
    final given =
        ((due * _scale + dollarDen - BigInt.one) ~/ dollarDen).toInt() *
        CounterCashRounding.usdStepCents;
    final changeExact =
        _halfUp(BigInt.from(given) * rate, _scale).toInt() - dueCdfCents;
    final change = changeExact <= 0
        ? 0
        : CounterCashRounding.nearestCdfStep(changeExact);
    return DollarsForFrancs(
      givenUsdCents: given,
      changeCdfCents: change,
      roundingCdfCents: changeExact - change,
      tenderRate: inverseRate(rateMicros),
    );
  }

  /// `1 / taux` à 12 décimales, l'égalité au-dessus : « 0.000350877193 ».
  static String inverseRate(int rateMicros) {
    final units = _halfUp(
      BigInt.from(10).pow(12) * _scale,
      BigInt.from(rateMicros),
    ).toString().padLeft(13, '0');
    return '${units.substring(0, units.length - 12)}.'
        '${units.substring(units.length - 12)}';
  }
}
