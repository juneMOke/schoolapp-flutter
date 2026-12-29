/// Le sexe d'un élève tel que l'équilibre d'une classe le compte. `other`
/// n'entre que dans l'effectif : ni fille ni garçon.
enum ClassGender {
  female('FEMALE'),
  male('MALE'),
  other('OTHER');

  const ClassGender(this.wire);

  final String wire;

  /// Les élèves arrivent en `FEMALE`/`MALE`, les titulaires en `F`/`M` (fichier
  /// du personnel).
  static ClassGender fromWire(String? value) => switch (value?.toUpperCase()) {
    'FEMALE' || 'F' => ClassGender.female,
    'MALE' || 'M' => ClassGender.male,
    _ => ClassGender.other,
  };
}
