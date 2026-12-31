/// Où en est une séance du journal, vue du professeur.
enum JournalStatus {
  /// Tout ce qu'il faut est écrit, la séance a commencé ou est passée.
  filled,

  /// Tout ce qu'il faut est écrit d'avance.
  prepared,

  /// Commencée sans être finie, ou la séance est en train de se tenir.
  inProgress,

  /// Rien d'écrit, la séance n'a pas encore commencé.
  toPrepare,

  /// Rien d'écrit, et la séance est passée.
  missing,

  /// Le serveur a refusé la dernière saisie : elle est à corriger.
  rejected,
}
