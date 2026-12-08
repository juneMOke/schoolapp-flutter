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

/// Une clôture qui tourne sur le serveur pour une étape ou une période
/// (`clotureEnCours` de `GET /academics/resultats/periodes`) : l'écran s'y
/// rattache après l'avoir quitté, ou depuis un autre poste.
class ClotureEnCours {
  final String clotureId;
  final int total;
  final int emis;

  const ClotureEnCours({
    required this.clotureId,
    required this.total,
    required this.emis,
  });

  /// `null` si absent (serveur plus ancien, rien en cours) ou sans id.
  static ClotureEnCours? fromApi(Object? value) {
    if (value is! Map) return null;
    final id = value['clotureId'];
    if (id is! String || id.trim().isEmpty) return null;
    int count(Object? v) => v is num ? v.toInt() : 0;
    return ClotureEnCours(
      clotureId: id.trim(),
      total: count(value['total']),
      emis: count(value['emis']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClotureEnCours &&
      other.clotureId == clotureId &&
      other.total == total &&
      other.emis == emis;

  @override
  int get hashCode => Object.hash(clotureId, total, emis);
}
