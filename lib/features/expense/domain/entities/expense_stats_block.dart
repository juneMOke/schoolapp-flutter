import 'package:equatable/equatable.dart';

/// Un montant (centimes de la devise du bloc) et le nombre de dépenses.
class ExpenseStatsTally extends Equatable {
  final int amount;
  final int count;

  const ExpenseStatsTally({required this.amount, required this.count});

  static const zero = ExpenseStatsTally(amount: 0, count: 0);

  bool get isZero => amount == 0 && count == 0;

  @override
  List<Object?> get props => [amount, count];
}

/// Pourquoi une devise n'a **pas** de pourcentage de tendance. Une valeur
/// inconnue rend `null` : la carte se tait plutôt que d'expliquer à faux.
enum ExpenseStatsTrendGap {
  notStarted,
  beforeSchoolYear,
  previousPeriodEmpty;

  static ExpenseStatsTrendGap? fromWire(Object? raw) =>
      switch (raw is String ? raw.trim().toUpperCase() : null) {
        'NOT_STARTED' => ExpenseStatsTrendGap.notStarted,
        'BEFORE_SCHOOL_YEAR' => ExpenseStatsTrendGap.beforeSchoolYear,
        'PREVIOUS_PERIOD_EMPTY' => ExpenseStatsTrendGap.previousPeriodEmpty,
        _ => null,
      };
}

/// Une plage comparée et son total (centimes de la devise du bloc).
class ExpenseStatsSpan extends Equatable {
  final DateTime from;
  final DateTime to;
  final int amount;

  const ExpenseStatsSpan({
    required this.from,
    required this.to,
    required this.amount,
  });

  @override
  List<Object?> get props => [from, to, amount];
}

/// La tendance du **total** d'une devise, à nombre de jours égal (règles de
/// `/finance-stats/fees`).
class ExpenseStatsTrend extends Equatable {
  /// Entier arrondi ; `null` = pas de pourcentage, **jamais** « 0 % ».
  final int? percent;
  final ExpenseStatsTrendGap? gap;
  final ExpenseStatsSpan? current;
  final ExpenseStatsSpan? previous;

  const ExpenseStatsTrend({
    this.percent,
    this.gap,
    this.current,
    this.previous,
  });

  static const none = ExpenseStatsTrend();

  @override
  List<Object?> get props => [percent, gap, current, previous];
}

/// Une barre de l'évolution : décaissé (au jour du paiement) et engagé (à la
/// date de dépense), en centimes.
class ExpenseStatsBucket extends Equatable {
  /// `AAAA-MM-JJ` (jour, ou 1er jour d'une tranche de 7 jours) ou `AAAA-MM`.
  final String key;
  final int disbursed;
  final int committed;

  /// La clé d'aujourd'hui.
  final bool current;

  const ExpenseStatsBucket({
    required this.key,
    required this.disbursed,
    required this.committed,
    required this.current,
  });

  int get total => disbursed + committed;

  @override
  List<Object?> get props => [key, disbursed, committed, current];
}

/// Un poste de dépense et sa part du total de la devise.
class ExpenseStatsTypeShare extends Equatable {
  final String typeId;
  final String? code;

  /// Le libellé du serveur — repli quand le référentiel local ne nomme pas
  /// le type.
  final String? label;
  final ExpenseStatsTally tally;

  /// Entier arrondi, de lecture seule (la somme peut valoir 99 à 101).
  final int sharePercent;
  final int rank;

  const ExpenseStatsTypeShare({
    required this.typeId,
    required this.code,
    required this.label,
    required this.tally,
    required this.sharePercent,
    required this.rank,
  });

  @override
  List<Object?> get props => [typeId, code, label, tally, sharePercent, rank];
}

/// Tout ce qu'une devise a fait sur la fenêtre — jamais additionné à une
/// autre devise.
class ExpenseStatsCurrencyBlock extends Equatable {
  final String currency;

  /// `PAID`, au jour du paiement.
  final ExpenseStatsTally disbursed;

  /// `APPROVED` non payées, à la date de dépense.
  final ExpenseStatsTally committed;

  /// Décaissé + engagé.
  final ExpenseStatsTally total;

  /// `PENDING`, **hors** du total.
  final ExpenseStatsTally pending;

  /// Avances au personnel, **comprises** dans le total.
  final ExpenseStatsTally staffAdvances;

  /// Dépôts en banque : **hors** de tout total (ce n'est pas une dépense).
  final ExpenseStatsTally transfers;
  final int averageAmount;
  final ExpenseStatsTrend trend;
  final List<ExpenseStatsBucket> series;

  /// Classés par montant décroissant, dans cette devise.
  final List<ExpenseStatsTypeShare> byType;

  /// La part de « Divers » dans le total.
  final ExpenseStatsTally misc;
  final int miscSharePercent;

  const ExpenseStatsCurrencyBlock({
    required this.currency,
    required this.disbursed,
    required this.committed,
    required this.total,
    required this.pending,
    required this.staffAdvances,
    required this.transfers,
    required this.averageAmount,
    required this.trend,
    required this.series,
    required this.byType,
    required this.misc,
    required this.miscSharePercent,
  });

  /// Rien dans cette devise : ni dépense, ni demande, ni dépôt en banque.
  bool get isQuiet => total.isZero && pending.isZero && transfers.isZero;

  @override
  List<Object?> get props => [
    currency,
    disbursed,
    committed,
    total,
    pending,
    staffAdvances,
    transfers,
    averageAmount,
    trend,
    series,
    byType,
    misc,
    miscSharePercent,
  ];
}
