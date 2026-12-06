import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';

/// Les cases de la fiche d'un cours : un élève par ligne, les notes d'une
/// étape en colonnes. Entrée descend à l'élève suivant, comme on recopie la
/// fiche papier d'un enseignant. Détenu par la fiche, libéré avec elle.
class CoteCourseFocus {
  final CoteCours cours;
  final List<String> students;
  final List<CoteColumn> columns;
  final Map<String, FocusNode> _nodes = {};

  CoteCourseFocus({
    required this.cours,
    required this.students,
    required List<CoteColumn> columns,
  }) : columns = [
         for (final c in columns)
           if (CoteFocusRegistry.isEditable(cours, c)) c,
       ];

  /// La ligne d'un élève, vue par une case de saisie.
  CoteCellRegistry rowOf(String studentId) => _Row(this, studentId);

  FocusNode _node(String studentId, String columnId) => _nodes.putIfAbsent(
    '$studentId|$columnId',
    () => FocusNode(debugLabel: 'cote $studentId $columnId'),
  );

  void _move(CoteCellKey from, CoteMove direction) {
    final row = students.indexOf(from.studentId);
    final col = columns.indexWhere((c) => c.id == from.colonneId);
    if (row < 0 || col < 0) return;
    final (r, c) = switch (direction) {
      CoteMove.down => (row + 1, col),
      CoteMove.up => (row - 1, col),
      CoteMove.right =>
        col + 1 < columns.length ? (row, col + 1) : (row + 1, 0),
      CoteMove.left => col > 0 ? (row, col - 1) : (row - 1, columns.length - 1),
    };
    if (r < 0 || r >= students.length || c < 0 || c >= columns.length) return;
    _node(students[r], columns[c].id).requestFocus();
  }

  /// La première case vide pour [isEmpty], dans l'ordre de lecture ; `null`
  /// quand la fiche est complète.
  FocusNode? firstEmpty(bool Function(String studentId, CoteColumn) isEmpty) {
    for (final student in students) {
      for (final column in columns) {
        if (isEmpty(student, column)) return _node(student, column.id);
      }
    }
    return null;
  }

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _nodes.clear();
  }
}

class _Row implements CoteCellRegistry {
  final CoteCourseFocus grid;
  final String studentId;

  const _Row(this.grid, this.studentId);

  @override
  CoteCellKey keyOf(CoteCours cours, CoteColumn column) => CoteCellKey(
    studentId: studentId,
    coursId: cours.coursId,
    colonneId: column.id,
    nature: column.nature,
  );

  @override
  FocusNode nodeFor(CoteCours cours, CoteColumn column) =>
      grid._node(studentId, column.id);

  @override
  void move(CoteCellKey from, CoteMove direction) =>
      grid._move(from, direction);
}
