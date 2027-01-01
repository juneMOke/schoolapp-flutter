import 'package:flutter/widgets.dart';

/// Les cases de la grille, pour qu'Entrée descende au niveau suivant du même
/// article, d'un cycle à l'autre (R8). Tab suit l'ordre de lecture.
class PriceGridFocus {
  final Map<(String, String), FocusNode> _nodes = {};

  FocusNode of(String articleId, String levelId) =>
      _nodes.putIfAbsent((articleId, levelId), FocusNode.new);

  /// Le niveau sous [levelId] ; au bout, l'article suivant repart en haut.
  void below(
    String articleId,
    String levelId, {
    required List<String> articles,
    required List<String> levels,
  }) {
    final row = levels.indexOf(levelId);
    if (row < 0) return;
    if (row + 1 < levels.length) {
      of(articleId, levels[row + 1]).requestFocus();
      return;
    }
    final column = articles.indexOf(articleId);
    if (column >= 0 && column + 1 < articles.length) {
      of(articles[column + 1], levels.first).requestFocus();
    }
  }

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
  }
}
