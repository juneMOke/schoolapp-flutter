/// Le lien d'un « nouveau payeur » avec l'élève (contrat Finances v2 §2.3) :
/// imprimé sur le reçu, il ne crée **aucun** tuteur.
///
/// Miroir de `RelationshipTypeDto` du serveur, qui ajoute **`SIBLING`** au
/// lien d'un tuteur. Propre à la finance plutôt qu'un ajout à
/// `RelationshipType` (inscription) : un frère ou une sœur paie au guichet,
/// il n'est pas un tuteur qu'on déclare. « Oncle / tante » vaut [uncle].
enum PayerRelationship {
  father('FATHER'),
  mother('MOTHER'),
  guardian('GUARDIAN'),
  uncle('UNCLE'),
  aunt('AUNT'),
  grandparent('GRANDPARENT'),
  sibling('SIBLING'),
  other('OTHER');

  const PayerRelationship(this.wire);

  /// La valeur de fil.
  final String wire;

  /// Le lien portant [value], `null` s'il est absent ou inconnu — jamais un
  /// repli inventé sur une pièce d'argent.
  static PayerRelationship? fromWire(String? value) {
    final upper = value?.trim().toUpperCase();
    for (final relationship in values) {
      if (relationship.wire == upper) return relationship;
    }
    return null;
  }
}
