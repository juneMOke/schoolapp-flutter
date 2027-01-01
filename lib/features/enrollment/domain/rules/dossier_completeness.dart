import 'package:school_app_flutter/core/helpers/phone_number_format.dart';

/// Valeur sentinelle d'un niveau d'adresse « Inconnu(e) » (ville, district,
/// commune, quartier), contrat back du 2026-12-01 : texte libre `UNKNOWN`,
/// reconnu après trim et sans tenir compte de la casse. La tablette la pose
/// en cascade aux niveaux inférieurs.
abstract final class AddressUnknown {
  static const String value = 'UNKNOWN';

  static bool matches(String? raw) => raw?.trim().toUpperCase() == value;
}

/// Ce qui manque à un dossier confirmé pour être « Inscrit » plutôt
/// qu'« Inscrit — à compléter » (R3, spec Inscriptions v1). L'ordre de
/// l'énumération est l'ordre d'affichage (« Il manque : Prénom, Adresse… »).
///
/// [wire] est le code partagé avec le serveur (`dossierMissing`).
enum DossierGap {
  firstName('FIRST_NAME'),
  birthDate('BIRTH_DATE'),
  birthPlace('BIRTH_PLACE'),

  /// v7 (Inscriptions v2.2, dossier R16) : nationalité absente, blanche ou
  /// égale à la sentinelle serveur « Non renseignée ».
  nationality('NATIONALITY'),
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

  /// Date de naissance (AAAA-MM-JJ). Absente ou vide : l'élève a été inscrit
  /// sans la connaître (vecteurs v5) — un manque, jamais une fausse date.
  final String? dateOfBirth;

  /// Lieu de naissance. Absent ou vide : lieu inconnu (vecteurs v6), un
  /// manque.
  final String? birthPlace;

  /// Nationalité (v7). Absente, blanche ou « Non renseignée » : un manque.
  final String? nationality;
  final String? municipality;
  final String? neighborhood;
  final List<Object?> previousYearValues;

  /// Numéros de chaque tuteur, un tableau par tuteur.
  final List<List<String>> guardianPhones;

  /// « Première scolarisation » (Q9, vecteurs v4) : l'année précédente n'est
  /// alors jamais un manque, même vide. Faux par défaut : un ancien dossier
  /// garde la règle d'avant.
  final bool firstSchooling;

  const DossierCompletenessInput({
    required this.firstName,
    required this.dateOfBirth,
    required this.birthPlace,
    required this.nationality,
    required this.municipality,
    required this.neighborhood,
    required this.previousYearValues,
    required this.guardianPhones,
    this.firstSchooling = false,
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
    if (_blank(input.dateOfBirth)) DossierGap.birthDate,
    if (_blank(input.birthPlace)) DossierGap.birthPlace,
    if (_blankNationality(input.nationality)) DossierGap.nationality,
    if (_blankAddress(input.municipality) || _blankAddress(input.neighborhood))
      DossierGap.address,
    if (!input.firstSchooling && !input.previousYearValues.any(_filled))
      DossierGap.previousYear,
    if (!input.guardianPhones.any(
      (phones) => phones.any(PhoneNumberFormat.isCompleteE164),
    ))
      DossierGap.guardian,
  ];

  static bool _blank(String? value) => value == null || value.trim().isEmpty;

  /// Sentinelle que le serveur écrivait quand la tablette envoyait un blanc
  /// (avant V500.8.0) : elle vaut absente, casse ignorée.
  static const String unknownNationality = 'non renseignée';

  static bool _blankNationality(String? value) =>
      _blank(value) || value!.trim().toLowerCase() == unknownNationality;

  /// Une adresse dite « Inconnue » ([AddressUnknown.value]) reste un manque.
  static bool _blankAddress(String? value) =>
      _blank(value) || AddressUnknown.matches(value);

  static bool _filled(Object? value) => switch (value) {
    null => false,
    final String text => text.trim().isNotEmpty,
    _ => true,
  };
}
