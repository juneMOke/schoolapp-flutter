import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres du palmarès comme le serveur les donne : deux décimales au
/// plus, virgule décimale, aucun zéro inutile sur un total ; le pourcentage
/// garde toujours ses deux décimales (décision du 2026-12-05).
abstract final class PalmaresFormat {
  static const dash = '—';

  /// « Nom Post-nom Prénom ».
  static String name(PalmaresEleve eleve) => [
    eleve.nom,
    eleve.postnom,
    eleve.prenom,
  ].where((part) => part != null && part.trim().isNotEmpty).join(' ');

  static String score(double? value) {
    if (value == null) return dash;
    final centis = (value * 100).round();
    final whole = centis ~/ 100;
    final rest = centis % 100;
    if (rest == 0) return '$whole';
    return '$whole,${rest % 10 == 0 ? rest ~/ 10 : rest.toString().padLeft(2, '0')}';
  }

  static String percent(double value) =>
      value.toStringAsFixed(2).replaceFirst('.', ',');

  static String place(AppLocalizations l10n, PalmaresEleve eleve) {
    final place = eleve.place;
    if (eleve.nonClasse || place == null) return l10n.palmaresNotRanked;
    return eleve.exAequo ? l10n.palmaresPlaceTied(place) : '$place';
  }
}
