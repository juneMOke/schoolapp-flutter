import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';

/// L'abrégé d'une branche en tête de colonne (« FRA », « MAT ») : le serveur
/// sert le nom entier, et dix-sept noms entiers ne tiennent pas sur une ligne.
/// Deux branches n'ont jamais le même abrégé ; le nom entier reste dans
/// l'info-bulle et dans la légende sous la grille.
abstract final class PalmaresCodes {
  static const _length = 3;

  /// Les mots qui ne nomment rien (« Éducation **de** la foi »).
  static const _minor = {
    'de',
    'du',
    'des',
    'la',
    'le',
    'les',
    'et',
    'en',
    "l'",
    "d'",
    'à',
  };

  /// Par `ligneId`, dans l'ordre des colonnes.
  static Map<String, String> of(List<PalmaresBranche> branches) {
    final taken = <String>{};
    final codes = <String, String>{};
    for (final branche in branches) {
      final name = branche.libelleCourt.trim().isEmpty
          ? branche.libelle
          : branche.libelleCourt;
      final code = _candidates(name).firstWhere(
        (candidate) => !taken.contains(candidate),
        orElse: () => _numbered(_candidates(name).first, taken),
      );
      taken.add(code);
      codes[branche.ligneId] = code;
    }
    return codes;
  }

  static Iterable<String> _candidates(String name) sync* {
    final words = name
        .split(RegExp(r"[\s\-'’]+"))
        .where((w) => w.isNotEmpty && !_minor.contains(w.toLowerCase()))
        .toList();
    if (words.isEmpty) {
      yield '?';
      return;
    }
    final first = words.first.toUpperCase();
    // Un nom déjà court (« TIC », « EPS ») reste tel quel.
    if (words.length == 1 && first.length <= _length + 1) {
      yield first;
      return;
    }
    yield _cut(first, _length);
    if (words.length > 1) {
      final second = words[1].toUpperCase();
      yield '${first[0]}${_cut(second, _length - 1)}';
      yield words.take(_length + 1).map((w) => w[0].toUpperCase()).join();
    }
    for (var n = _length + 1; n <= first.length; n++) {
      yield _cut(first, n);
    }
  }

  static String _cut(String word, int n) =>
      word.length <= n ? word : word.substring(0, n);

  static String _numbered(String base, Set<String> taken) {
    var i = 2;
    while (taken.contains('$base$i')) {
      i++;
    }
    return '$base$i';
  }
}
