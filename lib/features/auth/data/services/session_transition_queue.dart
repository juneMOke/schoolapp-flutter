/// Une seule transition de session à la fois : connexion, bascule d'école,
/// fermeture, tic de fraîcheur, application d'un renouvellement.
///
/// Chacune lit la session, attend, puis écrit ; entrelacées, un tic commencé
/// sous l'école A rouvrirait A après la bascule vers B.
///
/// ⚠️ **Non réentrante** : un corps qui attend un autre passage dans la file
/// s'attend lui-même. Et **aucun appel réseau dedans** : une requête lente
/// retiendrait la déconnexion.
class SessionTransitionQueue {
  /// La dernière transition en cours ; `null` quand la file est vide.
  Future<void>? _tail;

  Future<T> run<T>(Future<T> Function() body) {
    // File vide : on part tout de suite, sans s'accrocher à une étape finie.
    final ahead = _tail;
    final result = ahead == null ? body() : ahead.then((_) => body());
    late final Future<void> tail;
    void release() {
      if (identical(_tail, tail)) _tail = null;
    }

    // Une transition qui échoue ne bloque pas les suivantes.
    tail = result.then((_) => release(), onError: (Object _) => release());
    _tail = tail;
    return result;
  }
}
