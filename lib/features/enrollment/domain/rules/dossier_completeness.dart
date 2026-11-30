import 'package:school_app_flutter/core/helpers/phone_number_format.dart';

/// Ce qui manque à un dossier confirmé pour être « Inscrit » plutôt
/// qu'« Inscrit — à compléter » (R3, spec Inscriptions v1). L'ordre de
/// l'énumération est l'ordre d'affichage (« Il manque : Prénom, Adresse… »).
///
/// [wire] est le code partagé avec le serveur (`dossierMissing`).
enum DossierGap {
  firstName('FIRST_NAME'),
  address('ADDRESS'),
  previousYear('PREVIOUS_YEAR'),
  guardian('GUARDIAN');

  final String wire;
  const DossierGap(this.wire);

  static DossierGap? fromWire(String? value) {
    for (final gap in values) {
      if (gap.wire == value) return gap;
    }
    return null;
  }
}

/// Les seules données dont dépend la complétude.
///
/// [previousYearValues] : toutes les valeurs de l'étape « Année précédente »
/// (école, année, cycle, niveau, moyenne, rang, année validée), quel que soit
/// leur type. Une seule renseignée suffit : l'étape est facultative et
/// « rien de saisi » est le seul manque (R3).
class DossierCompletenessInput {
  final String? firstName;
  final String? municipality;
  final String? neighborhood;
  final List<Object?> previousYearValues;

  /// Numéros de chaque tuteur, un tableau par tuteur.
  final List<List<String>> guardianPhones;

  const DossierCompletenessInput({
    required this.firstName,
    required this.municipality,
    required this.neighborhood,
    required this.previousYearValues,
    required this.guardianPhones,
  });
}

/// Règle pure, jouée à l'identique au serveur : les vecteurs
/// `test/fixtures/inscriptions/dossier-completeness-vectors.json` en sont la
/// définition commune (même patron que le recouvrement).
///
/// Jamais stockée : la tablette la recalcule après chaque saisie, le serveur
/// à chaque lecture. Les pièces jointes n'y entrent pas.
abstract final class DossierCompleteness {
  static List<DossierGap> missing(DossierCompletenessInput input) => [
    if (_blank(input.firstName)) DossierGap.firstName,
    if (_blank(input.municipality) || _blank(input.neighborhood))
      DossierGap.address,
    if (!input.previousYearValues.any(_filled)) DossierGap.previousYear,
    if (!input.guardianPhones.any(
      (phones) => phones.any(PhoneNumberFormat.isCompleteE164),
    ))
      DossierGap.guardian,
  ];

  static bool _blank(String? value) => value == null || value.trim().isEmpty;

  static bool _filled(Object? value) => switch (value) {
    null => false,
    final String text => text.trim().isNotEmpty,
    _ => true,
  };
}
