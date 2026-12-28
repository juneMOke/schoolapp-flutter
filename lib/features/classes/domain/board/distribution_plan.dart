import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_balancer.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Un calcul montré avant d'être enregistré. Ses [lines] sont exactement
/// celles que `record` reçoit : on enregistre ce qu'on a vu.
///
/// Deux plans sont égaux s'ils montrent la même chose : mêmes élèves, mêmes
/// classes, mêmes effectifs de départ.
class DistributionPlan extends Equatable {
  final String levelId;
  final MovementKind kind;
  final List<MovementLine> lines;

  /// L'effectif de chaque classe avant et après.
  final Map<String, ClassLoad> before;
  final Map<String, ClassLoad> after;

  const DistributionPlan._({
    required this.levelId,
    required this.kind,
    required this.lines,
    required this.before,
    required this.after,
  });

  /// Le calcul de [kind] sur [level] ; `null` s'il n'a plus d'objet.
  static DistributionPlan? of(BoardLevel level, MovementKind kind) =>
      switch (kind) {
        MovementKind.distribution
            when level.distribution == LevelDistribution.toDistribute &&
                level.unplaced.isNotEmpty =>
          _place(level, kind),
        MovementKind.autoPlacement
            when level.classes.isNotEmpty && level.unplaced.isNotEmpty =>
          _place(level, kind),
        MovementKind.rebalance when level.classes.length > 1 => _build(
          level,
          kind,
          ClassBalancer.rebalance({
            for (final c in level.classes)
              c.id: c.active.map(_balanced).toList(growable: false),
          }),
        ),
        _ => null,
      };

  static BalancedStudent _balanced(BoardStudent s) => BalancedStudent(
    id: s.id,
    gender: s.gender,
    placedByHand: s.placement == StudentPlacement.manual,
  );

  static DistributionPlan _place(BoardLevel level, MovementKind kind) => _build(
    level,
    kind,
    ClassBalancer.place(
      loadsOf(level),
      level.unplaced.map(_balanced).toList(growable: false),
    ),
  );

  static Map<String, ClassLoad> loadsOf(BoardLevel level) => {
    for (final c in level.classes) c.id: c.load,
  };

  static DistributionPlan _build(
    BoardLevel level,
    MovementKind kind,
    List<ClassAssignment> assignments,
  ) {
    final before = loadsOf(level);
    final after = Map.of(before);
    final genders = {
      for (final s in level.classes.expand((c) => c.active)) s.id: s.gender,
      for (final s in level.unplaced) s.id: s.gender,
    };
    for (final a in assignments) {
      final gender = genders[a.studentId]!;
      after[a.to] = after[a.to]!.plus(gender);
      if (a.from case final from?) after[from] = after[from]!.minus(gender);
    }
    return DistributionPlan._(
      levelId: level.id,
      kind: kind,
      before: before,
      after: after,
      lines: [
        for (final a in assignments)
          MovementLine(studentId: a.studentId, from: a.from, to: a.to),
      ],
    );
  }

  /// Le même calcul sur une lecture plus récente.
  DistributionPlan? on(BoardLevel level) => of(level, kind);

  /// L'écart maximal entre classes une fois appliqué.
  int get gapAfter => ClassLoad.gapOf(after.values);

  /// Les classes qui reçoivent quelqu'un.
  int get classCount => {for (final l in lines) l.to}.length;

  @override
  List<Object?> get props => [levelId, kind, lines, before, after];
}
