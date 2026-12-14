import 'package:equatable/equatable.dart';

/// Les compteurs d'une ligne du tableau « Effectif par classe » (§2).
class RowCounts extends Equatable {
  final int girls;
  final int boys;
  final int total;
  final int newStudents;
  final int formerStudents;
  final int incomplete;
  final int withoutGuardian;

  /// `null` quand les arriérés ne sont pas disponibles (§6).
  final int? arrears;

  const RowCounts({
    required this.girls,
    required this.boys,
    required this.total,
    required this.newStudents,
    required this.formerStudents,
    required this.incomplete,
    required this.withoutGuardian,
    this.arrears,
  });

  static const RowCounts zero = RowCounts(
    girls: 0,
    boys: 0,
    total: 0,
    newStudents: 0,
    formerStudents: 0,
    incomplete: 0,
    withoutGuardian: 0,
  );

  @override
  List<Object?> get props => [
    girls,
    boys,
    total,
    newStudents,
    formerStudents,
    incomplete,
    withoutGuardian,
    arrears,
  ];
}

/// Une classe : son affectation ACTIVE de l'année porte ses élèves.
class ClassRow extends Equatable {
  final String classroomId;
  final String name;
  final String? levelId;
  final String? levelLabel;
  final RowCounts counts;

  const ClassRow({
    required this.classroomId,
    required this.name,
    this.levelId,
    this.levelLabel,
    required this.counts,
  });

  @override
  List<Object?> get props => [classroomId, name, levelId, levelLabel, counts];
}

/// Un cycle, dans l'ordre du référentiel, et ses classes non vides.
class CycleRow extends Equatable {
  final String cycleId;

  /// Donne la teinte du cycle (`cycleColorForCode`).
  final String? code;
  final String label;
  final int classCount;
  final int percentOfSchool;
  final RowCounts totals;
  final List<ClassRow> classes;

  const CycleRow({
    required this.cycleId,
    this.code,
    required this.label,
    required this.classCount,
    required this.percentOfSchool,
    required this.totals,
    required this.classes,
  });

  @override
  List<Object?> get props => [
    cycleId,
    code,
    label,
    classCount,
    percentOfSchool,
    totals,
    classes,
  ];
}

/// Le tableau entier : cycles, élèves sans classe, total de l'école.
class EnrollmentClassesTable extends Equatable {
  final List<CycleRow> cycles;

  /// Les élèves sans classe ACTIVE ; `null` s'il n'y en a pas.
  final RowCounts? unassigned;
  final RowCounts school;

  const EnrollmentClassesTable({
    required this.cycles,
    this.unassigned,
    required this.school,
  });

  /// La plus grande moitié d'une ligne de classe : l'échelle commune des
  /// barres filles | garçons, pour que deux lignes se comparent à l'œil.
  int get mirrorScaleMax {
    var max = 0;
    for (final cycle in cycles) {
      for (final c in cycle.classes) {
        if (c.counts.girls > max) max = c.counts.girls;
        if (c.counts.boys > max) max = c.counts.boys;
      }
    }
    final u = unassigned;
    if (u != null) {
      if (u.girls > max) max = u.girls;
      if (u.boys > max) max = u.boys;
    }
    return max;
  }

  int get classCount => cycles.fold(0, (sum, c) => sum + c.classes.length);

  @override
  List<Object?> get props => [cycles, unassigned, school];
}
