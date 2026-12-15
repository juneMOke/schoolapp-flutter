import 'package:equatable/equatable.dart';

/// Où en est un élève sur les frais d'une devise (U1/U2) : la pastille de la
/// colonne Frais. Dans cet ordre : soldé, rien versé, en partie.
enum FeeStatus { paid, nothingPaid, partial }

/// Les frais de l'année d'un élève dans **une** devise : Σ attendu et Σ payé
/// retenu (borné à l'attendu, créance par créance). Jamais converti ni
/// additionné à une autre devise.
class CurrencyFees extends Equatable {
  final String currency;
  final int dueCents;
  final int paidCents;

  const CurrencyFees({
    required this.currency,
    required this.dueCents,
    required this.paidCents,
  });

  int get remainingCents => dueCents - paidCents;

  /// Contrat §2.5 : Payé (reste 0, le tout exonéré compris) > Rien payé
  /// (payé 0) > Partiel.
  FeeStatus get status {
    if (remainingCents <= 0) return FeeStatus.paid;
    if (paidCents <= 0) return FeeStatus.nothingPaid;
    return FeeStatus.partial;
  }

  @override
  List<Object?> get props => [currency, dueCents, paidCents];
}

/// Les frais de l'année d'un élève, une ligne par devise, USD d'abord, puis
/// CDF, puis les autres par code. Vide = aucune créance (« — »).
class YearFees extends Equatable {
  final List<CurrencyFees> byCurrency;

  YearFees(Iterable<CurrencyFees> lines)
    : byCurrency = List.unmodifiable(lines.toList()..sort(_byCurrencyOrder));

  static const YearFees none = YearFees._empty();

  const YearFees._empty() : byCurrency = const [];

  bool get isEmpty => byCurrency.isEmpty;

  /// Le reste dû dans [currency] ; 0 sans créance dans cette devise.
  int remainingIn(String currency) {
    for (final line in byCurrency) {
      if (line.currency == currency) return line.remainingCents;
    }
    return 0;
  }

  /// Ordre des devises, partout où elles se suivent (contrat §1).
  static int currencyOrder(String a, String b) {
    final ra = _rank(a), rb = _rank(b);
    return ra != rb ? ra.compareTo(rb) : a.compareTo(b);
  }

  static int _rank(String code) => switch (code) {
    'USD' => 0,
    'CDF' => 1,
    _ => 2,
  };

  static int _byCurrencyOrder(CurrencyFees a, CurrencyFees b) =>
      currencyOrder(a.currency, b.currency);

  @override
  List<Object?> get props => [byCurrency];
}
