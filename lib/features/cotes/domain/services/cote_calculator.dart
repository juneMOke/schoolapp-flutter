import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_etape.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';

/// Les totaux d'un cours pour un élève, en centièmes.
class CoteCoursCalc extends Equatable {
  final int total;
  final int maxFilled;
  final int maxScope;

  const CoteCoursCalc({
    required this.total,
    required this.maxFilled,
    required this.maxScope,
  });

  /// Pourcentage entier sur les maxima remplis ; `null` si rien n'est rempli.
  int? get pct => gradePercent(total, maxFilled);

  @override
  List<Object?> get props => [total, maxFilled, maxScope];
}

/// Le bulletin d'un élève sur la portée. Le pourcentage est **provisoire** tant
/// que tout n'est pas rempli : il porte sur les maxima remplis, pas sur le
/// maximum complet, sinon un examen manquant ferait chuter 61/80 à 38 %.
class CoteEleveCalc extends Equatable {
  final int total;
  final int maxFilled;
  final int maxScope;
  final int filled;
  final int cells;
  final int invalid;
  final Map<String, CoteCoursCalc> cours;

  const CoteEleveCalc({
    required this.total,
    required this.maxFilled,
    required this.maxScope,
    required this.filled,
    required this.cells,
    required this.invalid,
    required this.cours,
  });

  int? get pct => gradePercent(total, maxFilled);

  /// En centièmes de pour-cent : la grandeur que compare le rang.
  int? get pctHundredths => maxFilled == 0
      ? null
      : (2 * total * 10000 + maxFilled) ~/ (2 * maxFilled);

  bool get complete => filled == cells && invalid == 0;
  bool get provisoire => filled < cells;

  @override
  List<Object?> get props => [
    total,
    maxFilled,
    maxScope,
    filled,
    cells,
    invalid,
    cours,
  ];
}

/// La place de chaque élève classé, et combien le sont.
class CoteRanking extends Equatable {
  final Map<String, int> rangs;
  final int classes;

  const CoteRanking({required this.rangs, required this.classes});

  @override
  List<Object?> get props => [rangs, classes];
}

class CoteProgress extends Equatable {
  final int filled;
  final int cells;
  final int complets;

  const CoteProgress({
    required this.filled,
    required this.cells,
    required this.complets,
  });

  @override
  List<Object?> get props => [filled, cells, complets];
}

/// Arrondi au plus proche, .5 vers le haut ; `null` sans maximum.
int? roundedPercent(int total, int max) =>
    max == 0 ? null : (2 * total * 100 + max) ~/ (2 * max);

/// Le pourcentage d'un résultat, comme aux autres pages : sous la moitié il se
/// tronque, pour que 49,5 ne s'affiche pas « 50 % » en rouge.
int? gradePercent(int total, int max) => max > 0 && total * 2 < max
    ? total * 100 ~/ max
    : roundedPercent(total, max);

/// Le calcul de l'écran : fonctions pures, sans dépendance Flutter. Le serveur
/// refait le sien et fait foi pour le bulletin.
class CoteCalculator {
  const CoteCalculator();

  /// [columns] : les colonnes de la portée, colonnes calculées ignorées. Une
  /// étape dont la portée montre les deux notes compte pour leur moyenne, sur
  /// son seul maximum ; une note seule (téléphone) compte pour elle-même.
  CoteEleveCalc calcEleve({
    required String studentId,
    required List<CoteCours> cours,
    required List<CoteColumn> columns,
    required CoteCellTable cells,
  }) {
    var total = 0, maxFilled = 0, maxScope = 0;
    var filled = 0, expected = 0, invalid = 0;
    final parCours = <String, CoteCoursCalc>{};
    final inputs = columns.where((c) => c.isInput).toList(growable: false);
    final inScope = {for (final c in inputs) c.id};
    for (final course in cours) {
      var courseTotal = 0, courseFilled = 0, courseScope = 0;
      for (final column in inputs) {
        if (!column.appliesTo(course)) continue;
        final cell = cells.cell(studentId, course.coursId, column.id);
        // Un cours arrêté n'attend plus de note : seules comptent les siennes.
        if (!course.arrete || (cell?.isFilled ?? false)) expected++;
        if (cell != null && cell.isInvalid) invalid++;
        if (cell?.isFilled ?? false) filled++;
        // L'éval d'une étape montrée en entier compte avec son total épreuves.
        if (column.isEvalEtape &&
            inScope.contains(column.sousPeriodeId) &&
            !course.epreuvesHorsCalcul.contains(column.sousPeriodeId)) {
          continue;
        }
        final paired =
            _pairsWithEval(column, course) && inScope.contains(column.evalId);
        final evalCell = paired
            ? cells.cell(studentId, course.coursId, column.evalId!)
            : null;
        // Hors calcul : ni points ni maximum pour cet élève.
        if ((cell?.isNeutralised ?? false) &&
            (!paired || (evalCell?.isNeutralised ?? false))) {
          continue;
        }
        final max = column.maxFor(course) * 100;
        courseScope += max;
        final score = paired
            ? _etapeOfCells(cell, evalCell)?.centis
            : _centisOf(cell);
        if (score == null) continue;
        courseTotal += score;
        courseFilled += max;
      }
      total += courseTotal;
      maxFilled += courseFilled;
      maxScope += courseScope;
      parCours[course.coursId] = CoteCoursCalc(
        total: courseTotal,
        maxFilled: courseFilled,
        maxScope: courseScope,
      );
    }
    return CoteEleveCalc(
      total: total,
      maxFilled: maxFilled,
      maxScope: maxScope,
      filled: filled,
      cells: expected,
      invalid: invalid,
      cours: parCours,
    );
  }

  /// L'étape d'un cours pour un élève : la moyenne des deux notes si le cours
  /// a une éval d'étape, sinon son total épreuves seul. [column] : la colonne
  /// de l'étape, saisie ou calculée.
  CoteEtape? etape({
    required String studentId,
    required CoteCours course,
    required CoteColumn column,
    required CoteCellTable cells,
  }) {
    final sousPeriodeId = column.kind == CoteColumnKind.periode
        ? column.id
        : column.sousPeriodeId;
    if (sousPeriodeId == null) return null;
    final te = cells.cell(studentId, course.coursId, sousPeriodeId);
    final evalId = column.evalId;
    if (evalId == null || !course.hasEvalEtape) {
      final centis = _centisOf(te);
      return centis == null ? null : CoteEtape(centis);
    }
    return _etapeOfCells(
      te,
      cells.cell(studentId, course.coursId, evalId),
      teOut: course.epreuvesHorsCalcul.contains(sousPeriodeId),
      eeOut: course.evalsHorsCalcul.contains(sousPeriodeId),
    );
  }

  /// [teOut], [eeOut] : la note est sortie du calcul pour toute la classe.
  static CoteEtape? _etapeOfCells(
    CoteCell? te,
    CoteCell? ee, {
    bool teOut = false,
    bool eeOut = false,
  }) => etapeOf(
    _centisOf(te),
    _centisOf(ee),
    teNeutralised: teOut || (te?.isNeutralised ?? false),
    eeNeutralised: eeOut || (ee?.isNeutralised ?? false),
  );

  static bool _pairsWithEval(CoteColumn column, CoteCours course) =>
      column.kind == CoteColumnKind.periode &&
      column.evalId != null &&
      course.hasEvalEtape &&
      !course.evalsHorsCalcul.contains(column.id);

  static int? _centisOf(CoteCell? cell) {
    final value = cell?.countedValue;
    return value == null ? null : toCentis(value);
  }

  /// La somme d'une colonne sur des cours, en centièmes. Un total de groupe
  /// additionne les étapes et l'examen de son groupe.
  int columnSum({
    required String studentId,
    required Iterable<CoteCours> cours,
    required CoteColumn column,
    required List<CoteColumn> year,
    required CoteCellTable cells,
  }) => columnScore(
    studentId: studentId,
    cours: cours,
    column: column,
    year: year,
    cells: cells,
  ).total;

  /// Cette somme et le maximum des seules cases remplies, en centièmes : une
  /// colonne à moitié saisie se juge sur ce qui est saisi, comme le pourcentage.
  /// Une note saisie compte seule ; une colonne d'étape compte la moyenne des
  /// deux notes ; un total, les étapes et l'examen de son groupe.
  ({int total, int maxFilled}) columnScore({
    required String studentId,
    required Iterable<CoteCours> cours,
    required CoteColumn column,
    required List<CoteColumn> year,
    required CoteCellTable cells,
  }) {
    final List<CoteColumn> sources = switch (column.kind) {
      CoteColumnKind.totalGroupe =>
        year
            .where(
              (c) =>
                  c.periodeId == column.periodeId &&
                  (c.kind == CoteColumnKind.periode || c.isExamen),
            )
            .toList(growable: false),
      _ => [column],
    };
    var total = 0, maxFilled = 0;
    for (final course in cours) {
      for (final source in sources) {
        final wholeEtape =
            source.kind == CoteColumnKind.etape ||
            (column.kind == CoteColumnKind.totalGroupe &&
                source.kind == CoteColumnKind.periode);
        final counted = wholeEtape
            ? !course.etapeHorsCalcul(source.sousPeriodeId ?? source.id)
            : source.appliesTo(course);
        if (!counted) continue;
        final int? score;
        if (wholeEtape) {
          score = etape(
            studentId: studentId,
            course: course,
            column: source,
            cells: cells,
          )?.centis;
        } else {
          score = _centisOf(cells.cell(studentId, course.coursId, source.id));
        }
        if (score == null) continue;
        total += score;
        maxFilled += source.maxFor(course) * 100;
      }
    }
    return (total: total, maxFilled: maxFilled);
  }

  /// Le maximum d'une colonne sur des cours, en points.
  int columnMax(Iterable<CoteCours> cours, CoteColumn column) => cours
      .where(column.appliesTo)
      .fold(0, (sum, course) => sum + column.maxFor(course));

  /// Le rang compare le pourcentage à 2 décimales, comme le bulletin : mêmes
  /// ex æquo. Sans aucune note, l'élève n'est pas classé.
  CoteRanking rank(Map<String, CoteEleveCalc> calcs) {
    final classes = <(String, int)>[
      for (final entry in calcs.entries)
        if (entry.value.filled > 0 && entry.value.pctHundredths != null)
          (entry.key, entry.value.pctHundredths!),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    final rangs = <String, int>{};
    for (var i = 0; i < classes.length; i++) {
      final tied = i > 0 && classes[i].$2 == classes[i - 1].$2;
      rangs[classes[i].$1] = tied ? rangs[classes[i - 1].$1]! : i + 1;
    }
    return CoteRanking(rangs: rangs, classes: classes.length);
  }

  CoteProgress progress(Iterable<CoteEleveCalc> calcs) {
    var filled = 0, cells = 0, complets = 0;
    for (final calc in calcs) {
      filled += calc.filled;
      cells += calc.cells;
      if (calc.cells > 0 && calc.complete) complets++;
    }
    return CoteProgress(filled: filled, cells: cells, complets: complets);
  }
}
