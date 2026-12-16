/// La dernière étape **enregistrée** d'un brouillon d'inscription
/// (Première inscription v2, F1). Fait de donnée, pas de parcours : c'est
/// l'écran qui en déduit l'étape à rouvrir et son numéro.
///
/// Stockée dans `enrollments.draft_stage` (palier v202), jamais poussée.
enum DraftStage {
  identity('IDENTITY'),
  address('ADDRESS'),
  previousYear('PREVIOUS_YEAR'),
  target('TARGET'),
  guardians('GUARDIANS'),

  // Assistant v2 : trois étapes de plus. Colonne TEXT, pas de palier ; un
  // poste plus ancien relit une valeur inconnue comme `null` (reprise au
  // début).
  attachments('ATTACHMENTS'),
  fees('FEES'),
  review('REVIEW');

  const DraftStage(this.wire);

  final String wire;

  static DraftStage? fromWire(String? value) {
    for (final stage in values) {
      if (stage.wire == value) return stage;
    }
    return null;
  }
}
