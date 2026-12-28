/// Le sexe d'un élève tel que l'équilibre d'une classe le compte. `other`
/// n'entre que dans l'effectif : ni fille ni garçon.
enum ClassGender {
  female('FEMALE'),
  male('MALE'),
  other('OTHER');

  const ClassGender(this.wire);

  final String wire;

  static ClassGender fromWire(String? value) => switch (value?.toUpperCase()) {
    'FEMALE' => ClassGender.female,
    'MALE' => ClassGender.male,
    _ => ClassGender.other,
  };
}
