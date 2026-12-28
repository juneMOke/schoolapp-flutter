import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// Retrouver une classe dans la lecture courante : une fenêtre ouverte garde
/// des identifiants, jamais une copie des classes.
extension BoardLookup on ClassesBoard {
  BoardClass? classById(String id) {
    for (final classroom in classes) {
      if (classroom.id == id) return classroom;
    }
    return null;
  }

  /// Dans l'ordre de [ids] ; une classe retirée depuis n'y est plus.
  List<BoardClass> classesOf(Iterable<String> ids) {
    final known = {for (final c in classes) c.id: c};
    return [for (final id in ids) ?known[id]];
  }
}
