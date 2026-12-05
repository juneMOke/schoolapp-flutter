/// Type d'erreur exposé au UI pour le module **résultats par classe**.
///
/// Identique à `CoursNotationErrorType` (convention projet) : **pas** de
/// `conflict` car cette feature est 100 % lecture (aucune écriture, aucun 409).
/// Partagé par les trois BLoCs (vue classe, vue focus, recherche « Par élève »).
/// Alimente l'anatomie d'erreur (network / auth401 / auth403 / server500).
enum ResultatsErrorType {
  none,
  network,
  notFound,
  validation,

  /// L'élève est désactivé (422 `STUDENT_SUSPENDED`) : ses résultats ne sont
  /// pas calculés. Réessayer n'y changerait rien.
  studentSuspended,
  // HTTP 403 -> UnauthorizedFailure -> forbidden (convention projet). Pas de
  // valeur `unauthorized` : elle ne serait jamais émise par les BLoCs.
  forbidden,
  invalidCredentials,
  server,

  /// 429 : le serveur compose déjà un long PDF (un seul à la fois). Plus tard,
  /// d'un geste de l'utilisateur, jamais en boucle.
  busy,
  storage,
  auth,
  unknown,
}
