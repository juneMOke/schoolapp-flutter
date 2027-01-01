import 'package:flutter/widgets.dart';

/// Le focus des boutons de carte d'un niveau, élève par élève : quand un
/// élève quitte sa liste au clavier, le suivant prend la main.
class StudentFocus {
  final _nodes = <String, FocusNode>{};

  FocusNode of(String studentId) => _nodes.putIfAbsent(
    studentId,
    () => FocusNode(debugLabel: 'élève $studentId'),
  );

  bool has(String studentId) => _nodes[studentId]?.hasFocus ?? false;

  /// Le voisin de [studentId] dans [shown] : le suivant, sinon le précédent.
  static String? neighbour(List<String> shown, String studentId) {
    final i = shown.indexOf(studentId);
    if (i < 0 || shown.length < 2) return null;
    return i + 1 < shown.length ? shown[i + 1] : shown[i - 1];
  }

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
  }
}
