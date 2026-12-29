import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// Les filtres des cartes de niveaux. Exclusifs : un niveau est dans un seul
/// des trois premiers, et ils font ensemble le total.
enum LevelFilter {
  toTreat('a-traiter'),
  distributed('repartis'),
  single('classe-unique'),
  all('tous');

  const LevelFilter(this.param);

  /// Sa valeur dans l'adresse.
  final String param;

  static LevelFilter? fromParam(String? value) =>
      values.where((f) => f.param == value).firstOrNull;

  bool matches(BoardLevel level) =>
      this == LevelFilter.all || of(level) == this;

  static LevelFilter of(BoardLevel level) {
    if (level.needsWork || level.isWaitingForClass) return LevelFilter.toTreat;
    return level.distribution == LevelDistribution.single
        ? LevelFilter.single
        : LevelFilter.distributed;
  }
}

extension LevelDistributionReading on BoardLevel {
  /// Des inscrits, et aucune classe où les mettre.
  bool get isWaitingForClass => classes.isEmpty && unplaced.isNotEmpty;

  /// Un niveau vide n'a rien à répartir.
  bool get hasStudents =>
      unplaced.isNotEmpty || classes.any((c) => c.students.isNotEmpty);

  /// La lettre suffit à dire la classe : pas « 6ème Bleue » et « 6ème
  /// Blanche ».
  bool get lettersTell =>
      {for (final c in classes) c.letter}.length == classes.length;

  int get suspendedCount =>
      classes.fold(0, (sum, c) => sum + c.suspended.length);

  BoardClass? classroom(String? id) =>
      classes.where((c) => c.id == id).firstOrNull;

  /// L'élève et la classe où il est ; classe nulle : à placer.
  (BoardStudent, BoardClass?)? find(String studentId) {
    for (final c in classes) {
      for (final s in c.students) {
        if (s.id == studentId) return (s, c);
      }
    }
    for (final s in unplaced) {
      if (s.id == studentId) return (s, null);
    }
    return null;
  }
}

/// Ce que comptent les tuiles et les filtres.
class LevelCounts {
  final List<BoardLevel> levels;
  final int unplaced;

  const LevelCounts._(this.levels, this.unplaced);

  factory LevelCounts.of(ClassesBoard board) {
    final levels = board.levels.where((l) => l.hasStudents).toList();
    return LevelCounts._(
      levels,
      levels.fold(0, (sum, l) => sum + l.unplaced.length),
    );
  }

  List<BoardLevel> matching(LevelFilter filter) =>
      levels.where(filter.matches).toList(growable: false);

  int of(LevelFilter filter) => levels.where(filter.matches).length;
}
