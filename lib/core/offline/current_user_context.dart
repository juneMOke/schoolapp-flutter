/// Holder mémoire de l'**uid** et du **schoolId** de l'utilisateur courant
/// (ADR-010 D-05).
///
/// Alimenté par la couche auth (login online/offline, check au démarrage) et
/// vidé au wipe/logout. `uid` est lu **au moment de l'écriture locale** par les
/// chemins offline pour estampiller `authorId` sur chaque payload `/sync` :
/// l'auteur est figé à la **saisie** (D-06), pas au moment de la synchro — même
/// si un autre utilisateur se connecte ensuite sur la tablette, l'écriture garde
/// son auteur. `schoolId` est l'école de la session : son fichier est attaché
/// AVANT que ce contexte la porte (MULTI_ECOLE_PLAN.md §10.2), et les
/// repositories de pull référentiel la lisent pour scoper leurs requêtes.
///
/// Le serveur (`SyncAttributionGuard`, A3) **rejette en 403** tout item d'outbox
/// dont `authorId ≠ uid` du JWT présenté : ce contexte est donc la source de
/// vérité front de l'attribution, mais **jamais** la frontière de sécurité
/// (c'est le serveur qui impose).
class CurrentUserContext {
  String? _uid;
  String? _schoolId;
  int _generation = 0;

  /// Numéro de la session ouverte : il change à chaque connexion, bascule
  /// d'école ou fermeture. Ce qui revient du réseau sous un ancien numéro
  /// appartient à une session qui n'existe plus.
  int get generation => _generation;

  final List<void Function()> _sessionListeners = [];

  /// Appelle [listener] à chaque changement de session. C'est par ici que se
  /// vide **toute mémoire gardée entre deux écrans** et qui ne porte pas sa
  /// propre clé de propriétaire ([ownerKey]) : sans cela, ce qui a été lu dans
  /// une école s'afficherait dans la suivante.
  void addSessionListener(void Function() listener) =>
      _sessionListeners.add(listener);

  void _advance() {
    _generation++;
    for (final listener in List.of(_sessionListeners)) {
      try {
        listener();
      } catch (_) {
        // Une mémoire qui échoue à se vider ne doit pas retenir la session.
      }
    }
  }

  /// Uid courant, ou `null` si aucune session active.
  String? get uid => _uid;

  /// SchoolId courant, ou `null` si aucune session active.
  String? get schoolId => _schoolId;

  /// Pose l'uid et le schoolId courants. Une valeur vide est traitée comme
  /// absente (uid inconnu = backend hérité sans claim `uid` → pas
  /// d'estampillage possible).
  ///
  /// Reposer le même couple (tic de fraîcheur) ne change pas de session, sauf
  /// [newSession] : une reconnexion porte des jetons neufs.
  void set(String? uid, {String? schoolId, bool newSession = false}) {
    final nextUid = (uid != null && uid.isNotEmpty) ? uid : null;
    final nextSchool = (schoolId != null && schoolId.isNotEmpty)
        ? schoolId
        : null;
    final changed = newSession || nextUid != _uid || nextSchool != _schoolId;
    _uid = nextUid;
    _schoolId = nextSchool;
    if (changed) _advance();
  }

  /// La clé du « propriétaire » d'une mémoire de session : le compte ET
  /// l'école. Une valeur posée sous une autre clé ne vaut plus.
  String get ownerKey => '$_uid@$_schoolId';

  void clear() {
    _uid = null;
    _schoolId = null;
    _advance();
  }
}
