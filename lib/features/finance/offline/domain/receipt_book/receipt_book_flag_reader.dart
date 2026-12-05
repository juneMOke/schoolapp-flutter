/// L'école a-t-elle activé le carnet de reçus (audit FAC-01) ?
///
/// Drapeau `SchoolDto.receiptBookNumbering`, posé par la **plateforme** une
/// fois l'accord écrit de l'école reçu (engagement La Fontaine du 28/10) ;
/// descendu avec le référentiel. Faux tant qu'il n'est pas dit : la tablette
/// garde alors le numéro provisoire `PROV-` et le numéro serveur.
abstract class ReceiptBookFlagReader {
  Future<bool> receiptBookNumbering();

  /// La base de la page `/v/` des QR signés (audit FAC-13), propre à
  /// l'environnement, `null` tant que le serveur ne l'a pas dite.
  Future<String?> receiptVerifyBaseUrl();
}
