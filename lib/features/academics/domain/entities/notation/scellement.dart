/// Où en sont les bulletins d'une étape ou d'une période (`scellement` de
/// `GET /academics/resultats/periodes`), calculé par le serveur à chaque appel.
enum Scellement {
  /// Aucune pièce en vigueur.
  aucun,

  /// Au moins une pièce, mais un élève actif de la classe n'en a pas : clôture
  /// coupée, élève arrivé après, pièce annulée. Elle se reprend.
  partiel,

  /// Chaque élève actif a sa pièce.
  complet;

  /// `AUCUN` | `PARTIEL` | `COMPLET`. Absent (serveur plus ancien) ou
  /// inconnu : aucun.
  static Scellement fromApi(Object? value) => switch (value) {
    'PARTIEL' => Scellement.partiel,
    'COMPLET' => Scellement.complet,
    _ => Scellement.aucun,
  };

  /// Pour l'ordre des étapes, une étape partielle compte comme scellée :
  /// exiger qu'elle soit complète bloquerait les suivantes à l'arrivée d'un
  /// seul élève.
  bool get scelle => this != Scellement.aucun;
}
