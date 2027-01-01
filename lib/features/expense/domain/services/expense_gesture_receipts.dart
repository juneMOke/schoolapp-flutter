/// Ce que le serveur a répondu à un geste.
enum ExpenseReceipt {
  accepted,

  /// Refusé, ou devancé par un collègue : la ligne locale porte déjà la suite.
  refused,

  /// Pas encore de réponse. Le geste reste en file et partira : ce n'est
  /// jamais un refus.
  sending,
}

/// Attendre l'accusé du dernier geste posé sur une dépense (contrat v2 §3).
abstract interface class ExpenseGestureReceipts {
  Future<ExpenseReceipt> ofLatest(String expenseId);
}
