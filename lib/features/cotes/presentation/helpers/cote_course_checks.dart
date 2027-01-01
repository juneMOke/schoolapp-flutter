import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';

/// Ce que l'élève avait à l'étape d'avant (R6) : sa note de P2 pendant P3, la
/// moyenne des périodes pendant l'examen.
class CoteReminder extends Equatable {
  /// Les étapes rappelées, dans l'ordre : une seule, ou celles de la moyenne.
  final List<CoteColumn> steps;
  final int centis;
  final int maxCentis;

  const CoteReminder({
    required this.steps,
    required this.centis,
    required this.maxCentis,
  });

  bool get isAverage => steps.length > 1;

  double get percent => centis * 100 / maxCentis;

  @override
  List<Object?> get props => [steps, centis, maxCentis];
}

enum CoteAlertKind {
  /// Un zéro : l'élève était peut-être absent.
  zero,

  /// Loin de l'étape d'avant : peut-être une faute de frappe.
  gap,
}

/// Une note « À vérifier » (R7). Elle compte comme les autres ; « C'est
/// juste » sur [keys] fait taire l'alerte.
class CoteAlert extends Equatable {
  final CoteAlertKind kind;
  final List<CoteCellKey> keys;

  const CoteAlert(this.kind, this.keys);

  @override
  List<Object?> get props => [kind, keys];
}

/// Les contrôles d'une fiche : le rappel et l'alerte de chaque élève.
class CoteCourseChecks {
  /// L'écart, en points de pourcentage, à partir duquel une note se signale.
  static const gapPoints = 40;

  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteCellTable cells;
  final List<CoteCourseUnit> _before;

  CoteCourseChecks({
    required this.cours,
    required this.unit,
    required this.cells,
    required List<CoteCourseUnit> units,
  }) : _before = _unitsBefore(units, unit, cours);

  /// Un examen se compare aux périodes de son groupe ; une période, à celle
  /// d'avant, même au trimestre précédent.
  static List<CoteCourseUnit> _unitsBefore(
    List<CoteCourseUnit> units,
    CoteCourseUnit unit,
    CoteCours cours,
  ) {
    final periods = [
      for (final u in units)
        if (!u.head.isExamen && u.inputsOf(cours).isNotEmpty) u,
    ];
    if (unit.head.isExamen) {
      return [
        for (final u in periods)
          if (u.head.periodeId == unit.head.periodeId) u,
      ];
    }
    final at = periods.indexWhere((u) => u.id == unit.id);
    return at > 0 ? [periods[at - 1]] : const [];
  }

  /// Les étapes que peut rappeler la fiche, pour l'en-tête « Rappel P2 ».
  List<CoteColumn> get reminderSteps => [for (final u in _before) u.head];

  CoteReminder? reminderOf(String studentId) {
    final steps = <CoteColumn>[];
    var total = 0;
    var max = 0;
    for (final before in _before) {
      final row = CoteCourseSummary.rowOf(
        studentId: studentId,
        cours: cours,
        unit: before,
        cells: cells,
      );
      final centis = row.centis;
      if (centis == null || row.maxCentis == 0) continue;
      steps.add(before.head);
      total += centis;
      max = row.maxCentis;
    }
    if (steps.isEmpty) return null;
    return CoteReminder(
      steps: steps,
      centis: (total / steps.length).round(),
      maxCentis: max,
    );
  }

  /// `null` : rien à vérifier. Seule une note posée se confirme : une moyenne
  /// d'évaluations n'est pas une frappe.
  CoteAlert? alertOf(String studentId, CoteCourseEntry row) {
    if (cours.arrete || row.status != CoteRowStatus.complete) return null;
    final entered = [
      for (final column in unit.inputsOf(cours))
        if (!column.locked)
          if (cells.cell(studentId, cours.coursId, column.id) case final cell?)
            if (cell.ownValue != null) cell,
    ];
    final zeros = [
      for (final cell in entered)
        if (cell.ownValue == 0 && !cell.isVerified) cell.key,
    ];
    if (zeros.isNotEmpty) return CoteAlert(CoteAlertKind.zero, zeros);
    if (entered.isEmpty || entered.any((c) => c.isVerified)) return null;
    final percent = row.percent;
    final reminder = reminderOf(studentId);
    if (percent == null || reminder == null) return null;
    if ((percent - reminder.percent).abs() < gapPoints) return null;
    return CoteAlert(CoteAlertKind.gap, [for (final c in entered) c.key]);
  }

  /// Les élèves dont une note est à vérifier.
  int alerts(CoteCourseSummary summary) =>
      summary.rows.entries.where((e) => alertOf(e.key, e.value) != null).length;
}
