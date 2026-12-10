import 'package:equatable/equatable.dart';

/// L'ordre des classes du classement (Recouvrement v3, § 4.1) : par taux, le
/// défaut, ou par reste dû décroissant. « Non affectés » reste à part.
/// Une année passée que le tableau de bord peut relire (v3, § 4) : le serveur
/// la compte tout entière échue.
class RecoveryPastYear extends Equatable {
  final String id;
  final String name;

  const RecoveryPastYear({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

enum RecoveryClassOrder {
  rate('RATE'),
  outstanding('OUTSTANDING');

  final String wire;

  const RecoveryClassOrder(this.wire);
}

/// Le reste dû des **années antérieures** de l'école, dans une devise, sur
/// les frais choisis et pour les élèves du périmètre (§ 4.2). Jamais dans le
/// taux, la règle ni les compteurs ; servi pour l'année en cours seulement.
class RecoveryPriorArrear extends Equatable {
  final String currency;
  final int outstandingInCents;

  /// Élèves qui en doivent dans cette devise.
  final int students;

  const RecoveryPriorArrear({
    required this.currency,
    required this.outstandingInCents,
    required this.students,
  });

  @override
  List<Object?> get props => [currency, outstandingInCents, students];
}

/// Le pas de la courbe, choisi par le serveur.
enum RecoveryEvolutionGranularity {
  week('WEEK'),
  month('MONTH');

  final String wire;

  const RecoveryEvolutionGranularity(this.wire);

  static RecoveryEvolutionGranularity fromWire(String? value) =>
      value == month.wire ? month : week;
}

/// Une devise à un point de la courbe : le dû émis au plus tard ce jour-là,
/// le payé qui lui revient, et leur taux (`null` sans dû).
class RecoveryEvolutionAmount extends Equatable {
  final String currency;
  final int dueInCents;
  final int paidInCents;
  final int? ratePercent;

  const RecoveryEvolutionAmount({
    required this.currency,
    required this.dueInCents,
    required this.paidInCents,
    this.ratePercent,
  });

  @override
  List<Object?> get props => [currency, dueInCents, paidInCents, ratePercent];
}

class RecoveryEvolutionPoint extends Equatable {
  /// Le dernier jour de la période, date civile.
  final DateTime periodEnd;

  /// Toutes les devises du périmètre, à 0 si besoin.
  final List<RecoveryEvolutionAmount> currencies;

  const RecoveryEvolutionPoint({
    required this.periodEnd,
    required this.currencies,
  });

  @override
  List<Object?> get props => [periodEnd, currencies];
}

/// La courbe du taux (§ 4.3) : du début de l'année à aujourd'hui, ou à sa fin
/// pour une année passée ; les échéances n'y entrent pas.
class RecoveryEvolution extends Equatable {
  final DateTime asOf;
  final RecoveryEvolutionGranularity granularity;
  final List<RecoveryEvolutionPoint> points;

  const RecoveryEvolution({
    required this.asOf,
    required this.granularity,
    required this.points,
  });

  /// Les devises de la courbe, dans l'ordre de leur première apparition.
  List<String> get currencies => [
    ...{
      for (final p in points)
        for (final c in p.currencies) c.currency,
    },
  ];

  @override
  List<Object?> get props => [asOf, granularity, points];
}
