import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart'
    show MarkEntry;

/// Les notes d'une évaluation en chiffres : saisies, attendues, moyenne,
/// étendue et répartition.
///
/// Mêmes règles que le serveur : une absence justifiée ne compte pas, une
/// absence non justifiée vaut 0, une note en attente n'est pas une saisie.
class EvaluationMarks extends Equatable {
  /// Élèves dont la note est décidée (points ou absence).
  final int entered;

  /// Élèves de la classe.
  final int expected;

  /// Moyenne en points ; nulle tant qu'aucune note ne compte.
  final double? average;
  final double? lowest;
  final double? highest;

  /// Élèves par tranche ; seules les tranches non vides y sont.
  final Map<MarkBand, int> bands;

  const EvaluationMarks({
    this.entered = 0,
    this.expected = 0,
    this.average,
    this.lowest,
    this.highest,
    this.bands = const {},
  });

  /// [students] : la classe actuelle. Les notes d'un élève parti ou désactivé
  /// restent en base mais ne comptent plus.
  factory EvaluationMarks.of(
    Iterable<MarkEntry> entries, {
    required Set<String> students,
    required double maxPoints,
  }) {
    var entered = 0;
    final counted = <double>[];
    for (final e in entries) {
      if (!students.contains(e.studentId)) continue;
      switch (e.statut) {
        case StatutNote.notee when e.points != null:
          entered++;
          counted.add(e.points!);
        case StatutNote.absentNonJustifie:
          entered++;
          counted.add(0);
        case StatutNote.absentJustifie:
          entered++;
        case StatutNote.notee || StatutNote.enAttente || StatutNote.unknown:
          break;
      }
    }
    if (counted.isEmpty || maxPoints <= 0) {
      return EvaluationMarks(entered: entered, expected: students.length);
    }
    final bands = <MarkBand, int>{};
    for (final points in counted) {
      bands.update(
        MarkBand.of(points / maxPoints * 100),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    return EvaluationMarks(
      entered: entered,
      expected: students.length,
      average: counted.reduce((a, b) => a + b) / counted.length,
      lowest: counted.reduce((a, b) => a < b ? a : b),
      highest: counted.reduce((a, b) => a > b ? a : b),
      bands: bands,
    );
  }

  bool get isComplete => expected > 0 && entered >= expected;

  int get missing => entered >= expected ? 0 : expected - entered;

  @override
  List<Object?> get props => [
    entered,
    expected,
    average,
    lowest,
    highest,
    bands,
  ];
}
