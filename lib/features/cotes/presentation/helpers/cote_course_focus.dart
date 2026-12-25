import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';

/// Les cases de la fiche d'un cours : un élève par ligne, les notes d'une
/// étape en colonnes. Entrée descend à l'élève suivant, comme on recopie la
/// fiche papier d'un enseignant. Détenu par la fiche, libéré avec elle. Il
/// prévient quand le focus change de case.
class CoteCourseFocus extends ChangeNotifier {
  final CoteCours cours;
  final List<String> students;
  final List<CoteColumn> columns;
  final Map<String, FocusNode> _nodes = {};

  /// Appelé avant de donner le focus à une case : « Un élève à la fois » montre
  /// d'abord son élève.
  ValueChanged<String>? onStudent;

  (String, String)? _current;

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

  FocusNode _node(String studentId, String columnId) =>
      _nodes.putIfAbsent('$studentId|$columnId', () {
        final node = FocusNode(debugLabel: 'cote $studentId $columnId');
        node.addListener(() {
          if (!node.hasFocus || _current == (studentId, columnId)) return;
          _current = (studentId, columnId);
          notifyListeners();
        });
        return node;
      });

  /// Le nœud d'une case pas encore montée prend le focus à son arrivée.
  void _focus(String studentId, String columnId) {
    onStudent?.call(studentId);
    _node(studentId, columnId).requestFocus();
  }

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
    _focus(students[r], columns[c].id);
  }

  /// La prochaine case vide après celle au focus, en repartant du début ;
  /// `null` quand la fiche est complète.
  (String, String)? _nextEmpty(
    bool Function(String studentId, CoteColumn) isEmpty,
  ) {
    final cells = [
      for (final student in students)
        for (final column in columns) (student, column),
    ];
    final at = cells.indexWhere((c) => (c.$1, c.$2.id) == _current);
    for (final (student, column) in [
      ...cells.skip(at + 1),
      ...cells.take(at + 1),
    ]) {
      if (isEmpty(student, column)) return (student, column.id);
    }
    return null;
  }

  /// L'élève de la prochaine case vide.
  String? nextStudentToFill(
    bool Function(String studentId, CoteColumn) isEmpty,
  ) => _nextEmpty(isEmpty)?.$1;

  void goToNextEmpty(bool Function(String studentId, CoteColumn) isEmpty) {
    final next = _nextEmpty(isEmpty);
    if (next != null) _focus(next.$1, next.$2);
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _nodes.clear();
    super.dispose();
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
