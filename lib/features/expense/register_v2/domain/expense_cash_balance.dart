/// Le solde de la caisse dans une devise, en centimes ; `null` quand on ne le
/// connaît pas : hors ligne, sans `treasury.read`, ou sans caisse dans cette
/// devise. Inconnu ne veut jamais dire « insuffisant » (contrat §2.3).
abstract interface class ExpenseCashBalance {
  Future<int?> of(String currency);
}
