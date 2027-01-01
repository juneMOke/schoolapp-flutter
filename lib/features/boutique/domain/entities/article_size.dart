/// Les tailles d'un article : un barème, déclaré par l'article, et la liste
/// ordonnée des tailles qu'il ouvre.
///
/// Les codes sont ceux du fil (contrat Boutique v2 §2). Une taille inconnue de
/// cette version reste affichable : elle garde son code et se range en dernier.
library;

enum SizeScheme {
  none('NONE', []),
  age('AGE', [
    'AGE_4',
    'AGE_6',
    'AGE_8',
    'AGE_10',
    'AGE_12',
    'AGE_14',
    'AGE_16',
  ]),
  letter('LETTER', ['S', 'M', 'L', 'XL']);

  final String wire;

  /// Les tailles dans l'ordre d'affichage. Vide pour un article sans taille.
  final List<String> sizes;

  const SizeScheme(this.wire, this.sizes);

  bool get hasSizes => sizes.isNotEmpty;

  /// Les clés de stock du barème : ses tailles, ou l'unique clé `null`.
  List<String?> get stockKeys => hasSizes ? sizes : const [null];

  /// Un barème inconnu vaut « sans taille » : la caisse vend l'article sans
  /// demander une taille qu'elle ne saurait pas proposer.
  static SizeScheme fromWire(String? wire) => values.firstWhere(
    (scheme) => scheme.wire == wire,
    orElse: () => SizeScheme.none,
  );
}

abstract final class ArticleSizes {
  static const String _agePrefix = 'AGE_';

  /// L'âge d'une taille « âge » (`AGE_6` → 6), `null` pour toute autre.
  static int? ageOf(String? size) => size != null && size.startsWith(_agePrefix)
      ? int.tryParse(size.substring(_agePrefix.length))
      : null;

  /// L'ordre d'affichage : celui du barème, les tailles inconnues à la fin.
  static int compare(String? a, String? b) {
    final byRank = _rank(a).compareTo(_rank(b));
    return byRank != 0 ? byRank : (a ?? '').compareTo(b ?? '');
  }

  static final List<String> _order = [
    for (final scheme in SizeScheme.values) ...scheme.sizes,
  ];

  static int _rank(String? size) {
    if (size == null) return -1;
    final index = _order.indexOf(size);
    return index < 0 ? _order.length : index;
  }
}
