import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';

/// Une branche vue par la classe : sa moyenne, sa meilleure note et combien
/// d'élèves y atteignent la moitié des points.
class PalmaresBranchStat {
  final PalmaresBranche branche;

  /// `null` quand aucun élève n'a de note dans la branche.
  final double? average;
  final double? best;
  final int passed;
  final int graded;

  const PalmaresBranchStat({
    required this.branche,
    required this.average,
    required this.best,
    required this.passed,
    required this.graded,
  });

  double? get averagePercent => _percent(average, branche.max);
  double? get bestPercent => _percent(best, branche.max);

  static double? _percent(double? value, double max) =>
      value == null || max <= 0 ? null : value / max * 100;
}

/// Ce que l'écran dit de la classe, tiré du palmarès servi : aucune donnée de
/// plus que celles du PDF, seulement regardées autrement. Les moyennes ne
/// comptent que les élèves classés, comme le pourcentage de classe.
class PalmaresStats {
  /// La moitié des points : le seuil de réussite des bulletins.
  static const passPercent = 50.0;

  /// Les tranches de la répartition, de 20 en 20.
  static const binWidth = 20;
  static const binCount = 5;

  final List<PalmaresEleve> ranked;
  final int effectif;
  final int girls;
  final int boys;
  final double? average;
  final double? lowest;
  final double? highest;
  final int passed;
  final List<int> bins;
  final List<PalmaresBranchStat> branches;

  const PalmaresStats._({
    required this.ranked,
    required this.effectif,
    required this.girls,
    required this.boys,
    required this.average,
    required this.lowest,
    required this.highest,
    required this.passed,
    required this.bins,
    required this.branches,
  });

  factory PalmaresStats.of(Palmares palmares) {
    final eleves = palmares.eleves;
    final ranked = [
      for (final e in eleves)
        if (!e.nonClasse && e.pourcentage != null) e,
    ]..sort((a, b) => (a.place ?? 0).compareTo(b.place ?? 0));
    final percents = [for (final e in ranked) e.pourcentage!];
    final bins = List.filled(binCount, 0);
    for (final p in percents) {
      bins[(p ~/ binWidth).clamp(0, binCount - 1)]++;
    }
    return PalmaresStats._(
      ranked: ranked,
      effectif: eleves.length,
      girls: eleves
          .where((e) => e.genre == ClassroomMemberGender.female)
          .length,
      boys: eleves.where((e) => e.genre == ClassroomMemberGender.male).length,
      average: percents.isEmpty
          ? null
          : percents.reduce((a, b) => a + b) / percents.length,
      lowest: percents.isEmpty
          ? null
          : percents.reduce((a, b) => a < b ? a : b),
      highest: percents.isEmpty
          ? null
          : percents.reduce((a, b) => a > b ? a : b),
      passed: percents.where((p) => p >= passPercent).length,
      bins: bins,
      branches: [
        for (final branche in palmares.branches) _branch(branche, ranked),
      ],
    );
  }

  static PalmaresBranchStat _branch(
    PalmaresBranche branche,
    List<PalmaresEleve> ranked,
  ) {
    final values = [
      for (final e in ranked)
        if (e.totaux[branche.ligneId] != null) e.totaux[branche.ligneId]!,
    ];
    return PalmaresBranchStat(
      branche: branche,
      average: values.isEmpty
          ? null
          : values.reduce((a, b) => a + b) / values.length,
      best: values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b),
      passed: values
          .where((v) => branche.max > 0 && v / branche.max * 100 >= passPercent)
          .length,
      graded: values.length,
    );
  }

  int get notRanked => effectif - ranked.length;

  /// Les branches notées, de la plus forte à la plus faible.
  List<PalmaresBranchStat> get byStrength => [
    for (final b in branches)
      if (b.averagePercent != null) b,
  ]..sort((a, b) => b.averagePercent!.compareTo(a.averagePercent!));

  int get weakBranches => branches
      .where((b) => (b.averagePercent ?? passPercent) < passPercent)
      .length;
}
