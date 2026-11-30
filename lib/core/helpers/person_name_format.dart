/// Identité d'une personne dans l'ordre **Nom · Post-nom · Prénom** (R33,
/// spec Inscriptions v1) : élèves, personnel, parents.
///
/// C'est l'ordre de tri de `PersonNameComparator` : une liste se lit dans
/// l'ordre où elle se range. Les parties vides ou absentes sont sautées, sans
/// double espace ; le prénom de l'élève est facultatif depuis la v1.
///
/// Générique (trois chaînes) pour la même raison que le comparateur : le
/// socle ne dépend pas des entités des features.
abstract final class PersonNameFormat {
  static String full({String? lastName, String? surname, String? firstName}) =>
      [lastName, surname, firstName]
          .map((part) => part?.trim() ?? '')
          .where((part) => part.isNotEmpty)
          .join(' ');
}
