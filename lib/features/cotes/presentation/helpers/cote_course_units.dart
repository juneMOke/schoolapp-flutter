import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';

/// Ce qu'on saisit d'un bloc dans la fiche d'un cours : une étape (son total
/// épreuves, son éval d'étape, et la moyenne des deux calculée) ou un examen.
class CoteCourseUnit {
  final CoteColumn head;
  final List<CoteColumn> inputs;

  /// La moyenne « :2 » de l'étape, quand la grille a une éval d'étape.
  final CoteColumn? result;

  const CoteCourseUnit({required this.head, required this.inputs, this.result});

  String get id => head.id;

  List<CoteColumn> inputsOf(CoteCours cours) => [
    for (final c in inputs)
      if (c.appliesTo(cours)) c,
  ];

  /// Les étapes et les examens de l'année, dans l'ordre de la grille.
  static List<CoteCourseUnit> of(List<CoteColumn> year) => [
    for (final column in year)
      if (column.kind == CoteColumnKind.periode)
        CoteCourseUnit(
          head: column,
          inputs: [
            column,
            ...year.where(
              (c) =>
                  c.kind == CoteColumnKind.evalEtape &&
                  c.sousPeriodeId == column.id,
            ),
          ],
          result: year
              .where(
                (c) =>
                    c.kind == CoteColumnKind.etape &&
                    c.sousPeriodeId == column.id,
              )
              .firstOrNull,
        )
      else if (column.kind == CoteColumnKind.examen)
        CoteCourseUnit(head: column, inputs: [column]),
  ];
}

enum CoteRowStatus { empty, partial, complete, invalid }

/// Une ligne de la fiche : où en est l'élève, et la note qui le résume — la
/// moyenne de l'étape, ou la note seule d'un examen —, en centièmes.
class CoteCourseEntry {
  final CoteRowStatus status;
  final int? centis;
  final int maxCentis;

  /// Absent ou dispensé : la ligne est renseignée, sans note.
  final CoteStatut? statut;

  const CoteCourseEntry({
    required this.status,
    required this.centis,
    required this.maxCentis,
    this.statut,
  });

  double? get percent =>
      centis == null || maxCentis == 0 ? null : centis! * 100 / maxCentis;
}

/// Les chiffres de la fiche d'un cours pour une étape.
class CoteCourseSummary {
  /// Les tranches de la répartition, de 20 en 20.
  static const binWidth = 20;
  static const binCount = 5;

  final Map<String, CoteCourseEntry> rows;

  const CoteCourseSummary(this.rows);

  static const _calculator = CoteCalculator();

  factory CoteCourseSummary.of({
    required List<CoteEleve> eleves,
    required CoteCours cours,
    required CoteCourseUnit unit,
    required CoteCellTable cells,
  }) => CoteCourseSummary({
    for (final e in eleves)
      e.studentId: rowOf(
        studentId: e.studentId,
        cours: cours,
        unit: unit,
        cells: cells,
      ),
  });

  static CoteCourseEntry rowOf({
    required String studentId,
    required CoteCours cours,
    required CoteCourseUnit unit,
    required CoteCellTable cells,
  }) {
    final inputs = unit.inputsOf(cours);
    var filled = 0;
    var invalid = false;
    CoteStatut? firstStatut;
    for (final column in inputs) {
      final cell = cells.cell(studentId, cours.coursId, column.id);
      firstStatut ??= cell?.displayedStatut;
      if (cell?.isInvalid ?? false) invalid = true;
      if (cell?.isFilled ?? false) filled++;
    }
    final status = invalid
        ? CoteRowStatus.invalid
        : filled == 0
        ? CoteRowStatus.empty
        : filled < inputs.length
        ? CoteRowStatus.partial
        : CoteRowStatus.complete;
    // Une étape en deux notes n'est neutralisée que si les deux le sont.
    final statut = status == CoteRowStatus.complete ? firstStatut : null;
    final result = unit.result;
    if (result != null) {
      final etape = _calculator.etape(
        studentId: studentId,
        course: cours,
        column: result,
        cells: cells,
      );
      return CoteCourseEntry(
        status: status,
        centis: etape?.centis,
        maxCentis: result.maxFor(cours) * 100,
        statut: etape == null ? statut : null,
      );
    }
    final value = cells
        .cell(studentId, cours.coursId, unit.head.id)
        ?.countedValue;
    return CoteCourseEntry(
      status: status,
      centis: value == null ? null : toCentis(value),
      maxCentis: unit.head.maxFor(cours) * 100,
      statut: value == null ? statut : null,
    );
  }

  Iterable<CoteCourseEntry> get _scored =>
      rows.values.where((r) => r.centis != null);

  int get complete =>
      rows.values.where((r) => r.status == CoteRowStatus.complete).length;

  double? get averagePercent {
    final scored = [for (final r in _scored) r.percent!];
    return scored.isEmpty
        ? null
        : scored.reduce((a, b) => a + b) / scored.length;
  }

  int? get bestCentis {
    final scored = [for (final r in _scored) r.centis!];
    return scored.isEmpty ? null : scored.reduce((a, b) => a > b ? a : b);
  }

  int? get lowestCentis {
    final scored = [for (final r in _scored) r.centis!];
    return scored.isEmpty ? null : scored.reduce((a, b) => a < b ? a : b);
  }

  /// Les lignes hors barème (S8).
  int get invalid =>
      rows.values.where((r) => r.status == CoteRowStatus.invalid).length;

  /// Le maximum de la note qui résume la ligne, en centièmes.
  int get maxCentis => rows.values.firstOrNull?.maxCentis ?? 0;

  int get below => _scored.where((r) => r.centis! * 2 < r.maxCentis).length;

  List<int> get bins {
    final bins = List.filled(binCount, 0);
    for (final r in _scored) {
      bins[(r.percent! ~/ binWidth).clamp(0, binCount - 1)]++;
    }
    return bins;
  }
}

/// Où en est une étape sur toute la classe : les cases renseignées sur les
/// cases attendues, cours par cours, comme sur la fiche de l'étape. Une étape
/// à deux notes attend deux cases ; un cours sans examen n'attend rien.
class CoteCourseProgress {
  final int filled;
  final int expected;

  const CoteCourseProgress(this.filled, this.expected);

  factory CoteCourseProgress.ofUnit({
    required List<CoteEleve> eleves,
    required List<CoteCours> cours,
    required CoteCourseUnit unit,
    required CoteCellTable cells,
  }) {
    var filled = 0, expected = 0;
    for (final c in cours) {
      for (final column in unit.inputsOf(c)) {
        for (final e in eleves) {
          final cell = cells.cell(e.studentId, c.coursId, column.id);
          final done = cell?.isFilled ?? false;
          if (done) filled++;
          // Un cours arrêté n'attend plus de note.
          if (done || !c.arrete) expected++;
        }
      }
    }
    return CoteCourseProgress(filled, expected);
  }

  factory CoteCourseProgress.sum(Iterable<CoteCourseProgress> parts) =>
      CoteCourseProgress(
        parts.fold(0, (sum, p) => sum + p.filled),
        parts.fold(0, (sum, p) => sum + p.expected),
      );

  /// De 0 à 1.
  double get fraction => expected == 0 ? 0 : filled / expected;

  bool get started => filled > 0;
  bool get complete => expected > 0 && filled == expected;

  /// Le % affiché, le même que sur la fiche (contrat lot 1, §1) : au plus
  /// proche, mais 100 veut dire complet et 0 veut dire rien.
  int get percent {
    if (filled == 0 || expected == 0) return 0;
    if (filled >= expected) return 100;
    return roundedPercent(filled, expected)!.clamp(1, 99);
  }
}
