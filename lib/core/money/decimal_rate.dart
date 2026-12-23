import 'package:school_app_flutter/core/money/exchange_rate.dart';

/// Un taux décimal **exact** : `units / 10^scale`, sans flottant.
///
/// Les micro-unités d'[ExchangeRate] tiennent six décimales, comme l'ancien
/// `numeric(18,6)` du serveur. Le guichet v2 en exige davantage : un frais en
/// francs réglé en dollars porte le taux **inverse** à douze décimales
/// (`1 / 2 850 = 0.000350877193`, avenant A2), que six décimales arrondiraient
/// à `0.000351` — 0,4 FC perdu par dollar, et un rapprochement faux.
///
/// Sert à juger un versement comme le serveur (`BigDecimal`) et à écrire le
/// taux sur le fil tel qu'il a été calculé.
final class DecimalRate {
  /// Le nombre entier de « 10^-[scale] ».
  final BigInt units;

  /// Le nombre de décimales.
  final int scale;

  const DecimalRate._(this.units, this.scale);

  static final _pattern = RegExp(r'^\d+(\.\d+)?$');

  /// Lit `« 2850 »`, `« 2850.5 »` ou `« 0.000350877193 »`. `null` pour une
  /// chaîne qui n'est pas un décimal positif sans signe ni exposant.
  static DecimalRate? tryParse(String? text) {
    final value = text?.trim();
    if (value == null || !_pattern.hasMatch(value)) return null;
    final [whole, ...rest] = value.split('.');
    final fraction = rest.isEmpty ? '' : rest.single;
    return DecimalRate._(BigInt.parse('$whole$fraction'), fraction.length);
  }

  /// Lit un taux du fil, chaîne ou nombre JSON, **sans jamais échouer** :
  /// `null` s'il est absent ou illisible. Un nombre passe par sa forme
  /// décimale la plus courte, qui le restitue tel que le serveur l'a écrit
  /// tant qu'il tient en quinze chiffres significatifs.
  static DecimalRate? fromWire(Object? value) => switch (value) {
    final String text => tryParse(text),
    final int whole => tryParse(whole.toString()),
    final double real when real.isFinite && real > 0 => tryParse(
      real.toString().contains('e')
          ? real
                .toStringAsFixed(12)
                .replaceFirst(RegExp(r'0+$'), '')
                .replaceFirst(RegExp(r'\.$'), '')
          : real.toString(),
    ),
    _ => null,
  };

  /// Le même taux depuis des micro-unités (six décimales).
  factory DecimalRate.fromMicros(int rateMicros) =>
      DecimalRate._(BigInt.from(rateMicros), 6);

  /// Strictement positif : un taux nul diviserait de l'argent.
  bool get isPositive => units > BigInt.zero;

  BigInt get _denominator => BigInt.from(10).pow(scale);

  /// Le taux au plus proche en micro-unités, l'égalité au-dessus (jamais
  /// moins de 1 pour un taux positif) : la forme que lisent les écrans.
  int get roundedMicros {
    final micros = _halfUp(
      units * BigInt.from(ExchangeRate.scale),
      _denominator,
    ).toInt();
    return micros < 1 && isPositive ? 1 : micros;
  }

  /// Des centimes **reçus** ramenés au pivot : `reçu ÷ taux`, au centime le
  /// plus proche, l'égalité au-dessus — `TauxDeGuichet.versPivot` du serveur.
  int toPivot(int receivedCents) {
    final value = BigInt.from(receivedCents) * _denominator;
    if (receivedCents >= 0) return _halfUp(value, units).toInt();
    return -_halfUp(-value, units).toInt();
  }

  /// Des centimes du **pivot** exprimés en devise reçue : `pivot × taux`, au
  /// centime le plus proche, l'égalité au-dessus (symétrique pour un montant
  /// négatif) — la règle d'`ExchangeRates.convertCents`, au taux exact.
  int fromPivot(int pivotCents) {
    final value = BigInt.from(pivotCents.abs()) * units;
    final cents = _halfUp(value, _denominator).toInt();
    return pivotCents < 0 ? -cents : cents;
  }

  /// Le taux est-il inférieur à 1 ? C'est le cas du taux **inverse** d'un
  /// frais en francs réglé en dollars (`0.000350877193`), illisible tel quel.
  bool get isBelowOne => units < _denominator;

  /// L'inverse du taux en micro-unités, au plus proche, l'égalité au-dessus :
  /// `1 / 0.000350877193` → `2 850 000 000` (2 850 FC pour 1 \$). `0` pour un
  /// taux nul.
  int get inverseMicros => isPositive
      ? _halfUp(_denominator * BigInt.from(ExchangeRate.scale), units).toInt()
      : 0;

  /// La forme décimale, sans zéro inutile : `« 2850 »`, `« 2850.5 »`,
  /// `« 0.000350877193 »`.
  String toDecimalString() {
    if (scale == 0) return units.toString();
    final digits = units.toString().padLeft(scale + 1, '0');
    final whole = digits.substring(0, digits.length - scale);
    final fraction = digits
        .substring(digits.length - scale)
        .replaceFirst(RegExp(r'0+$'), '');
    return fraction.isEmpty ? whole : '$whole.$fraction';
  }

  /// Le taux tient-il exactement en micro-unités ?
  bool get fitsMicros =>
      DecimalRate.fromMicros(roundedMicros).toDecimalString() ==
      toDecimalString();

  /// `a / b` au plus proche, l'égalité au-dessus (a ≥ 0, b > 0).
  static BigInt _halfUp(BigInt a, BigInt b) =>
      (a * BigInt.two + b) ~/ (b * BigInt.two);

  @override
  String toString() => toDecimalString();
}
