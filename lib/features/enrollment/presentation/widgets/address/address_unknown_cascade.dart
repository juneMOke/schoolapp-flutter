import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// « Inconnu(e) » dans les listes de l'adresse (recette 2026-12-01).
///
/// Chaque niveau (ville, district, commune, quartier) propose la valeur
/// [AddressUnknown.value] en tête. Un niveau inconnu rend inconnus tous ceux
/// du dessous : leur liste ne propose plus qu'« Inconnu(e) ». Le dossier
/// reste « à compléter » (R3) — dire qu'on ne sait pas n'est pas savoir.
abstract final class AddressUnknownCascade {
  /// Options d'un niveau : « Inconnu(e) » puis le catalogue ; seulement
  /// « Inconnu(e) » quand le niveau parent l'est.
  static List<String> options(List<String> catalog, {String? parent}) =>
      AddressUnknown.matches(parent)
      ? const [AddressUnknown.value]
      : [
          AddressUnknown.value,
          ...catalog.where((option) => !AddressUnknown.matches(option)),
        ];

  /// Vrai si l'un des niveaux est inconnu : le catalogue ne doit alors ni
  /// résoudre ni compléter la saisie.
  static bool anyUnknown(Iterable<String?> levels) =>
      levels.any(AddressUnknown.matches);
}
