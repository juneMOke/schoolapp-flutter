import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';

/// Le texte comme le serveur le compare (`Texts.fold`, `WordPrefix`), pour
/// que l'écran et l'export disent la même chose (contrat §2.3, §2.4).
abstract final class FirstEnrollmentText {
  /// Marques combinantes (un « é » saisi décomposé) : retirées, comme le
  /// serveur retire toutes les `\p{M}` après NFD.
  static final _marks = RegExp(r'\p{M}', unicode: true);

  /// Tout ce qui n'est ni lettre ni chiffre sépare deux mots (espace, tiret,
  /// apostrophe droite ou typographique, point…).
  static final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Plié : sans espaces autour, sans accents, en minuscules, ligatures
  /// dépliées.
  static String fold(String value) =>
      SearchNormalizationHelper.normalize(value.trim().replaceAll(_marks, ''));

  static List<String> words(String value) =>
      fold(value).split(_separators).where((w) => w.isNotEmpty).toList();

  /// Chaque mot saisi commence un mot du champ, dans n'importe quel ordre :
  /// « jean claude » trouve « Jean-Claude », « sele » trouve « N’Sele ».
  /// Saisie vide : tout passe.
  static bool startsWords(String field, String term) {
    final wanted = words(term);
    if (wanted.isEmpty) return true;
    final have = words(field);
    return wanted.every((w) => have.any((h) => h.startsWith(w)));
  }

  /// Comparaison de deux textes pliés ; un vide n'a pas de traitement à
  /// part.
  static int compare(String? a, String? b) =>
      fold(a ?? '').compareTo(fold(b ?? ''));
}
