/// Les arrondis d'espèces du guichet de facturation (spec Finances v2 ▸
/// Encaissement, R6), tranchés par le user le 2026-12-18.
///
/// Propres au guichet : la Boutique garde la règle de `TenderSettlement`
/// (le tiroir conserve exactement réglé × taux).
///
/// Montants en centimes, pour les deux devises.
abstract final class CounterCashRounding {
  /// Le pas des espèces en francs : 500 FC.
  static const int cdfStepCents = 500 * 100;

  /// Le pas des espèces en dollars : 1 $.
  static const int usdStepCents = 100;

  /// Un frais en dollars réglé en francs : la contre-valeur exacte arrondie au
  /// multiple de 500 FC **le plus proche**, l'égalité montant
  /// (94 050 → 94 000 ; 94 450 → 94 500 ; 94 250 → 94 500).
  static int nearestCdfStep(int exactCdfCents) {
    assert(exactCdfCents >= 0, 'un montant à régler n’est jamais négatif');
    return (exactCdfCents + cdfStepCents ~/ 2) ~/ cdfStepCents * cdfStepCents;
  }

  /// Un frais en francs réglé en dollars : le dollar **supérieur**
  /// (29,82 $ → 30 $) ; le surplus se rend en francs.
  static int ceilUsdStep(int exactUsdCents) {
    assert(exactUsdCents >= 0, 'un montant à régler n’est jamais négatif');
    return (exactUsdCents + usdStepCents - 1) ~/ usdStepCents * usdStepCents;
  }
}
