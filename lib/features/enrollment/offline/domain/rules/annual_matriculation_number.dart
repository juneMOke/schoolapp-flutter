/// Le matricule de l'année, « GO-M1-000014 » : le préfixe et la séquence du
/// matricule classique (`GO-2026-000014`), le code catalogue du niveau.
///
/// C'est celui que l'école lit partout. Le classique reste la seule **clé** :
/// l'annuel suit le niveau et peut se répéter d'une année à l'autre, il ne
/// s'envoie donc jamais au serveur.
///
/// Miroir de `AnnualMatriculationNumber` au serveur, pour ne pas attendre la
/// synchronisation suivante après une confirmation ; la valeur descendue du
/// serveur remplace toujours celle-ci.
abstract final class AnnualMatriculationNumber {
  static final _classic = RegExp(r'^(.+)-\d{4}-(\d{6})$');

  /// `null` quand le niveau est hors catalogue ou que le matricule ne suit pas
  /// le format généré (importé, saisi à la main).
  static String? compose(String? classic, String? catalogLevelCode) {
    final code = catalogLevelCode?.trim() ?? '';
    final match = _classic.firstMatch(classic?.trim() ?? '');
    if (code.isEmpty || match == null) return null;
    return '${match[1]}-$code-${match[2]}';
  }

  /// L'annuel, le classique à défaut.
  static String? shown({String? annual, String? classic}) =>
      [annual, classic].where((m) => m?.trim().isNotEmpty ?? false).firstOrNull;
}
