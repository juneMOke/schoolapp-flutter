import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_checks.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';

import '../bloc/fake_cotes_repository.dart';

/// « À vérifier » et le rappel de l'étape d'avant (spec Saisie v2, R6 et R7).
void main() {
  CoteCell cell(
    String col, {
    double? cote,
    double? calculee,
    CoteStatut? statut,
    bool verifiee = false,
  }) => CoteCell(
    key: demoKey(col),
    serverCote: cote,
    calculee: calculee,
    serverStatut: statut,
    serverVerifiee: verifiee,
  );

  final units = CoteCourseUnit.of(yearColumns(demoClasse));

  (CoteCourseChecks, CoteCourseEntry) at(String unitId, List<CoteCell> cells) {
    final unit = units.firstWhere((u) => u.id == unitId);
    final table = CoteCellTable.of(cells);
    return (
      CoteCourseChecks(cours: demoFr, unit: unit, cells: table, units: units),
      CoteCourseSummary.rowOf(
        studentId: 'e1',
        cours: demoFr,
        unit: unit,
        cells: table,
      ),
    );
  }

  CoteAlert? alert(String unitId, List<CoteCell> cells) {
    final (checks, row) = at(unitId, cells);
    return checks.alertOf('e1', row);
  }

  test('un zéro se signale, jusqu\'à « C\'est juste »', () {
    expect(alert('P1', [cell('P1', cote: 0)])?.kind, CoteAlertKind.zero);
    expect(alert('P1', [cell('P1', cote: 0, verifiee: true)]), isNull);
  });

  test('l\'écart se signale à 40 points, pas à 35', () {
    final p1 = cell('P1', cote: 17);

    expect(alert('P2', [p1, cell('P2', cote: 9)])?.kind, CoteAlertKind.gap);
    expect(alert('P2', [p1, cell('P2', cote: 10)]), isNull);
    expect(alert('P2', [p1, cell('P2', cote: 9, verifiee: true)]), isNull);
  });

  test('rien à confirmer sur une moyenne d\'évaluations ou un statut', () {
    expect(alert('P1', [cell('P1', calculee: 0)]), isNull);
    expect(alert('P1', [cell('P1', statut: CoteStatut.absent)]), isNull);
  });

  test('la première étape de l\'année n\'a pas de rappel', () {
    expect(at('P1', const []).$1.reminderSteps, isEmpty);
  });

  test('l\'examen rappelle la moyenne de ses périodes', () {
    final (checks, _) = at('S1', [cell('P1', cote: 12), cell('P2', cote: 11)]);
    final reminder = checks.reminderOf('e1')!;

    expect(reminder.isAverage, isTrue);
    expect((reminder.centis, reminder.maxCentis), (1150, 2000));
  });

  test('un absent ne compte pas dans le rappel', () {
    final (checks, _) = at('S1', [
      cell('P1', cote: 12),
      cell('P2', statut: CoteStatut.absent),
    ]);

    expect(checks.reminderOf('e1')!.centis, 1200);
  });

  test('un statut fait une ligne complète, sans note', () {
    final (_, row) = at('P1', [cell('P1', statut: CoteStatut.dispense)]);

    expect(row.status, CoteRowStatus.complete);
    expect((row.centis, row.statut), (null, CoteStatut.dispense));
  });
}
