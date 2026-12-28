import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';

/// Le nom court d'une classe sous sa barre : « 1ère », « 2e », « 1ère Sci »,
/// et la lettre quand le niveau a plusieurs classes.
abstract final class ClassDashLabel {
  static final _ordinal = RegExp(r'^\d+\S*');
  static final _eme = RegExp(r'(\d)[èée]me$', caseSensitive: false);
  static final _spaces = RegExp(r'\s+');

  /// Les mots d'un niveau qui ne disent pas l'option.
  static const _filler = {
    'annee',
    'humanites',
    'humanite',
    'secondaire',
    'section',
    'option',
    'des',
  };

  static const _optionLength = 3;

  static String of(ClassDashRow row) {
    final words = row.level.name.trim().split(_spaces);
    final ranked = _ordinal.hasMatch(words.first);
    return [
      ranked
          ? words.first.replaceFirstMapped(_eme, (m) => '${m[1]}e')
          : words.first,
      if (ranked && _hasOptions(row.family)) ?_option(words.skip(1)),
      if (row.level.classes.length > 1) row.classroom.letter,
    ].join(' ');
  }

  static bool _hasOptions(CycleFamily family) =>
      family == CycleFamily.humanites || family == CycleFamily.other;

  static String? _option(Iterable<String> words) {
    for (final word in words) {
      final bare = word.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
      if (bare.length < _optionLength ||
          _filler.contains(SearchNormalizationHelper.normalize(bare))) {
        continue;
      }
      final cut = bare.substring(0, _optionLength);
      return cut[0].toUpperCase() + cut.substring(1).toLowerCase();
    }
    return null;
  }
}
