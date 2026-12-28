import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// Une classe du tableau de bord, comptée une seule fois : tuiles, cycles,
/// graphique et tableau lisent les mêmes lignes.
class ClassDashRow extends Equatable {
  final BoardClass classroom;
  final BoardLevel level;
  final CycleFamily family;
  final String cycleKey;

  /// Rang dans la structure de l'école : départage les égalités de tri.
  final int order;

  /// L'effectif : les élèves actifs.
  final ClassLoad load;
  final int inactive;
  final String? code;

  ClassDashRow({
    required this.classroom,
    required this.level,
    required this.family,
    required this.cycleKey,
    required this.order,
  }) : load = classroom.load,
       inactive = classroom.suspended.length,
       code = level.codeOf(classroom);

  String get id => classroom.id;

  @override
  List<Object?> get props => [classroom, level, family, cycleKey, order];
}

/// Un cycle qui a au moins une classe.
class ClassDashCycle extends Equatable {
  /// Ce que l'adresse retient : la famille, ou l'identifiant du cycle quand
  /// l'école en a plusieurs de la même famille.
  final String key;
  final CycleFamily family;
  final String name;
  final List<ClassDashRow> rows;
  final ClassLoad load;
  final int inactive;

  ClassDashCycle({
    required this.key,
    required this.family,
    required this.name,
    required this.rows,
  }) : load = ClassDashFigures.loadOf(rows),
       inactive = ClassDashFigures.inactiveOf(rows);

  @override
  List<Object?> get props => [key, family, name, rows];
}

/// Les chiffres du tableau de bord, tirés de la lecture commune.
class ClassDashFigures extends Equatable {
  final List<ClassDashCycle> cycles;
  final ClassLoad load;
  final int inactive;

  ClassDashFigures._(this.cycles)
    : load = cycles.fold(const ClassLoad(), (sum, c) => sum + c.load),
      inactive = cycles.fold(0, (sum, c) => sum + c.inactive);

  factory ClassDashFigures.of(ClassesBoard board) {
    var order = 0;
    final cycles = <ClassDashCycle>[];
    for (final cycle in board.cycles) {
      if (cycle.levels.every((l) => l.classes.isEmpty)) continue;
      final key = _keyOf(cycle, board.cycles);
      cycles.add(
        ClassDashCycle(
          key: key,
          family: cycle.family,
          name: cycle.name,
          rows: [
            for (final level in cycle.levels)
              for (final classroom in level.classes)
                ClassDashRow(
                  classroom: classroom,
                  level: level,
                  family: cycle.family,
                  cycleKey: key,
                  order: order++,
                ),
          ],
        ),
      );
    }
    return ClassDashFigures._(cycles);
  }

  static String _keyOf(BoardCycle cycle, List<BoardCycle> all) {
    final alone = all.where((c) => c.family == cycle.family).length == 1;
    return alone && cycle.family != CycleFamily.other
        ? cycle.family.name
        : cycle.levels.first.cycleId;
  }

  List<ClassDashRow> get rows => [for (final c in cycles) ...c.rows];

  int get classCount => cycles.fold(0, (sum, c) => sum + c.rows.length);

  double get average => averageOf(load.total, classCount);

  ClassDashCycle? cycle(String? key) {
    for (final cycle in cycles) {
      if (cycle.key == key) return cycle;
    }
    return null;
  }

  /// Le cycle du graphique : [key], sinon le primaire, sinon le premier.
  ClassDashCycle? chartCycle(String? key) =>
      cycle(key) ?? cycle(CycleFamily.primaire.name) ?? cycles.firstOrNull;

  static ClassLoad loadOf(Iterable<ClassDashRow> rows) =>
      rows.fold(const ClassLoad(), (sum, r) => sum + r.load);

  static int inactiveOf(Iterable<ClassDashRow> rows) =>
      rows.fold(0, (sum, r) => sum + r.inactive);

  static double averageOf(int students, int classes) =>
      classes == 0 ? 0 : students / classes;

  /// Une part en pour cent, arrondie ; zéro quand il n'y a personne.
  static int percent(int part, int whole) =>
      whole == 0 ? 0 : (part * 100 / whole).round();

  @override
  List<Object?> get props => [cycles];
}
