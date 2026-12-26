import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';

/// Les matières proposées à la saisie d'un enseignant. Comme les fonctions,
/// ce sont des **valeurs envoyées au serveur** : elles ne se traduisent pas.
/// Une matière absente d'ici se tape librement.
abstract final class StaffSubjectCatalog {
  static const List<String> subjects = [
    'Anglais',
    'Arts plastiques',
    'Biologie',
    'Chimie',
    'Comptabilité',
    'Cours technique',
    'Dessin',
    'Droit',
    'Économie politique',
    'Éducation à la vie',
    'Éducation civique et morale',
    'Éducation physique',
    'Électricité',
    'Esthétique',
    'Français',
    'Géographie',
    'Histoire',
    'Informatique',
    'Kikongo',
    'Latin',
    'Lingala',
    'Mathématiques',
    'Mécanique',
    'Microbiologie',
    'Musique',
    'Pédagogie',
    'Philosophie',
    'Physique',
    'Psychologie',
    'Religion',
    'Sciences',
    'Sociologie',
    'Statistique',
    'Swahili',
    'Technologie',
    'Tshiluba',
  ];

  /// Les lettres à taper avant qu'une suggestion n'apparaisse.
  static const int minLetters = 2;
  static const int maxSuggestions = 6;

  /// Les matières répondant à [text], celles déjà [chosen] écartées : celles
  /// qui commencent ainsi d'abord. Vide sous [minLetters] lettres.
  static List<String> suggest(String text, {required List<String> chosen}) {
    final wanted = _fold(text);
    if (wanted.length < minLetters) return const [];
    final taken = chosen.map(_fold).toSet();
    final starts = <String>[];
    final contains = <String>[];
    for (final subject in subjects) {
      final folded = _fold(subject);
      if (taken.contains(folded)) continue;
      if (folded.startsWith(wanted)) {
        starts.add(subject);
      } else if (folded.contains(wanted)) {
        contains.add(subject);
      }
    }
    return [...starts, ...contains].take(maxSuggestions).toList();
  }

  /// [text] est-il déjà dans [subjects], aux accents et à la casse près ?
  static bool holds(Iterable<String> subjects, String text) {
    final wanted = _fold(text);
    return subjects.any((subject) => _fold(subject) == wanted);
  }

  static String _fold(String value) =>
      SearchNormalizationHelper.normalize(value).trim();
}
