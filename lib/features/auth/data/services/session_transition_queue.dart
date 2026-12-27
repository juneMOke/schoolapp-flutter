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
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() body) {
    final result = _tail.then((_) => body());
    // Une transition qui échoue ne bloque pas les suivantes.
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
