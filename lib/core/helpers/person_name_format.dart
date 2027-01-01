/// Identité d'une personne, règle commune de l'application et des documents
/// (avenant 6, recette Première inscription v2 du 15/12) : **NOM POST-NOM
/// Prénom** — élèves, tuteurs, personnel.
///
/// - nom et post-nom en MAJUSCULES (accents compris) ;
/// - prénom : majuscule en tête de chaque mot et de chaque partie à trait
///   d'union ou après une apostrophe (' ou ’), le reste en minuscules
///   (« JEAN-PIERRE » → « Jean-Pierre », « N'SELE » → « N'Sele ») ;
/// - espaces rognés et ramenés à un seul ;
/// - une partie vide ou de remplissage (« N/A », « NA », « - », « — »,
///   « . », « X », sans égard à la casse) ne s'affiche pas, sans double
///   espace ; une identité toute vide rend une chaîne vide (la cellule
///   décide de son « — »).
///
/// Les données gardent leur forme stockée : seul l'affichage est normé. Le
/// serveur applique la même règle à ses pièces, vérifiée sur les vecteurs
/// partagés `test/fixtures/identity/person-name-vectors.json`.
///
/// C'est l'ordre de tri de `PersonNameComparator` : une liste se lit dans
/// l'ordre où elle se range. Générique (trois chaînes) : le socle ne dépend
/// pas des entités des features.
abstract final class PersonNameFormat {
  static const _fillers = {'n/a', 'na', '-', '—', '.', 'x'};
  static final _spaces = RegExp(r'\s+');
  static final _wordStart = RegExp(r"(^|[\s\-'’])([^\s\-'’])");

  /// « NOM POST-NOM Prénom ».
  static String full({String? lastName, String? surname, String? firstName}) =>
      [
        family(lastName: lastName, surname: surname),
        given(firstName),
      ].where((part) => part.isNotEmpty).join(' ');

  /// « NOM POST-NOM » : la partie en gras des listes.
  static String family({String? lastName, String? surname}) => [
    clean(lastName),
    clean(surname),
  ].where((part) => part.isNotEmpty).join(' ').toUpperCase();

  /// « Prénom », vide s'il manque.
  static String given(String? firstName) =>
      clean(firstName).toLowerCase().replaceAllMapped(
        _wordStart,
        (m) => '${m.group(1)}${m.group(2)!.toUpperCase()}',
      );

  /// La partie rognée, ou vide si elle ne dit rien (« N/A »…).
  static String clean(String? part) {
    final trimmed = (part ?? '').trim().replaceAll(_spaces, ' ');
    return _fillers.contains(trimmed.toLowerCase()) ? '' : trimmed;
  }
}
