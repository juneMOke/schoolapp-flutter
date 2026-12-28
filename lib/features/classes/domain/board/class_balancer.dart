import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';

/// Un élève vu par le moteur de répartition.
class BalancedStudent extends Equatable {
  final String id;
  final ClassGender gender;

  /// Placé à la main : le rééquilibrage ne le déplace qu'en dernier recours.
  final bool placedByHand;

  const BalancedStudent({
    required this.id,
    required this.gender,
    this.placedByHand = false,
  });

  @override
  List<Object?> get props => [id, gender, placedByHand];
}

/// Un élève et la classe où il va ; [from] est nul pour un premier placement.
class ClassAssignment extends Equatable {
  final String studentId;
  final String? from;
  final String to;

  const ClassAssignment({required this.studentId, required this.to, this.from});

  @override
  List<Object?> get props => [studentId, from, to];
}

/// Les trois calculs de la page Répartition (contrat Classes v2, « Règles de
/// répartition »). Purs et déterministes : le serveur applique la liste reçue
/// sans la recalculer, ce que l'aperçu montre est donc ce qui s'enregistre.
///
/// Les classes arrivent dans l'ordre de leur nom, les élèves dans l'ordre
/// alphabétique : cet ordre départage.
abstract final class ClassBalancer {
  static const _order = [
    ClassGender.female,
    ClassGender.male,
    ClassGender.other,
  ];

  /// La classe qui a le moins d'élèves de ce sexe, puis la moins chargée, puis
  /// la première. `null` si [loads] est vide ou réduite à [except].
  static String? recommend(
    Map<String, ClassLoad> loads,
    ClassGender gender, {
    String? except,
  }) {
    String? best;
    for (final id in loads.keys) {
      if (id == except) continue;
      if (best == null || _isBetter(loads[id]!, loads[best]!, gender)) {
        best = id;
      }
    }
    return best;
  }

  static bool _isBetter(ClassLoad a, ClassLoad b, ClassGender gender) {
    final bySex = a.of(gender).compareTo(b.of(gender));
    return bySex != 0 ? bySex < 0 : a.total < b.total;
  }

  /// Place [students] sans toucher à ceux qui ont déjà une classe : filles,
  /// puis garçons, puis autres.
  static List<ClassAssignment> place(
    Map<String, ClassLoad> loads,
    List<BalancedStudent> students,
  ) {
    if (loads.isEmpty) return const [];
    final current = Map.of(loads);
    final result = <ClassAssignment>[];
    for (final gender in _order) {
      for (final student in students.where((s) => s.gender == gender)) {
        final to = recommend(current, gender)!;
        current[to] = current[to]!.plus(gender);
        result.add(ClassAssignment(studentId: student.id, to: to));
      }
    }
    return result;
  }

  /// Le plus petit nombre de transferts qui ramène l'écart à 1 au plus ; vide
  /// si le niveau l'est déjà. À nombre égal, le moins d'élèves placés à la
  /// main.
  static List<ClassAssignment> rebalance(
    Map<String, List<BalancedStudent>> rosters,
  ) {
    final ids = rosters.keys.toList(growable: false);
    final loads = [
      for (final id in ids) ClassLoad.of(rosters[id]!.map((s) => s.gender)),
    ];
    if (ClassLoad.gapOf(loads) <= 1) return const [];
    final target = _bestTarget(ids, rosters, loads);
    return [
      for (final gender in _order)
        ..._movesFor(gender, ids, rosters, loads, target),
    ];
  }

  /// La cible : chaque sexe réparti à un élève près, l'effectif aussi. Les
  /// classes qui reçoivent l'élève de plus se choisissent par programmation
  /// dynamique : le nombre de classes d'un niveau reste petit, mais essayer
  /// toutes les combinaisons des trois sexes ne tiendrait pas au-delà.
  static List<ClassLoad> _bestTarget(
    List<String> ids,
    Map<String, List<BalancedStudent>> rosters,
    List<ClassLoad> loads,
  ) {
    final n = ids.length;
    final sum = loads.reduce((a, b) => a + b);
    final base = {for (final g in _order) g: sum.of(g) ~/ n};
    final extra = {for (final g in _order) g: sum.of(g) % n};
    final floor = base.values.reduce((a, b) => a + b);
    // Un effectif à un élève près : les suppléments d'une classe valent
    // `low` ou `low + 1`.
    final extras = extra.values.reduce((a, b) => a + b);
    final low = extras ~/ n;

    var states = <(int, int, int), _Plan>{(0, 0, 0): const _Plan(0, 0, [])};
    for (var i = 0; i < n; i++) {
      final next = <(int, int, int), _Plan>{};
      for (final MapEntry(key: used, value: plan) in states.entries) {
        for (var mask = 0; mask < 8; mask++) {
          final f = mask & 1, m = (mask >> 1) & 1, o = (mask >> 2) & 1;
          final given = f + m + o;
          if (given != low && given != low + 1) continue;
          final key = (used.$1 + f, used.$2 + m, used.$3 + o);
          if (key.$1 > extra[ClassGender.female]! ||
              key.$2 > extra[ClassGender.male]! ||
              key.$3 > extra[ClassGender.other]!) {
            continue;
          }
          final load = ClassLoad(
            girls: base[ClassGender.female]! + f,
            boys: base[ClassGender.male]! + m,
            others: base[ClassGender.other]! + o,
          );
          final candidate = plan.add(
            load,
            _leaving(rosters[ids[i]]!, loads[i], load),
          );
          final known = next[key];
          if (known == null || candidate.isBetterThan(known)) {
            next[key] = candidate;
          }
        }
      }
      states = next;
    }
    assert(floor * n + extras == sum.total, 'personne ne se perd');
    return states[(
          extra[ClassGender.female]!,
          extra[ClassGender.male]!,
          extra[ClassGender.other]!,
        )]!
        .loads;
  }

  /// Combien quittent la classe pour atteindre [target], et combien d'entre
  /// eux ont été placés à la main faute d'autre choix.
  static (int moves, int byHand) _leaving(
    List<BalancedStudent> roster,
    ClassLoad load,
    ClassLoad target,
  ) {
    var moves = 0, byHand = 0;
    for (final gender in _order) {
      final out = load.of(gender) - target.of(gender);
      if (out <= 0) continue;
      final free = roster
          .where((s) => s.gender == gender && !s.placedByHand)
          .length;
      moves += out;
      if (out > free) byHand += out - free;
    }
    return (moves, byHand);
  }

  static List<ClassAssignment> _movesFor(
    ClassGender gender,
    List<String> ids,
    Map<String, List<BalancedStudent>> rosters,
    List<ClassLoad> loads,
    List<ClassLoad> target,
  ) {
    final leaving = <(BalancedStudent, String)>[];
    final seats = <String>[];
    for (var i = 0; i < ids.length; i++) {
      final delta = loads[i].of(gender) - target[i].of(gender);
      if (delta < 0) seats.addAll(List.filled(-delta, ids[i]));
      if (delta <= 0) continue;
      final same = rosters[ids[i]]!.where((s) => s.gender == gender);
      // Les derniers de la liste partent les premiers ; les placés à la main
      // en dernier recours.
      final candidates = [
        ...same.where((s) => !s.placedByHand).toList().reversed,
        ...same.where((s) => s.placedByHand).toList().reversed,
      ];
      leaving.addAll(candidates.take(delta).map((s) => (s, ids[i])));
    }
    return [
      for (final (index, (student, from)) in leaving.indexed)
        ClassAssignment(studentId: student.id, from: from, to: seats[index]),
    ];
  }
}

class _Plan {
  final int moves;
  final int byHand;
  final List<ClassLoad> loads;

  const _Plan(this.moves, this.byHand, this.loads);

  _Plan add(ClassLoad load, (int, int) cost) =>
      _Plan(moves + cost.$1, byHand + cost.$2, [...loads, load]);

  bool isBetterThan(_Plan other) =>
      moves != other.moves ? moves < other.moves : byHand < other.byHand;
}
