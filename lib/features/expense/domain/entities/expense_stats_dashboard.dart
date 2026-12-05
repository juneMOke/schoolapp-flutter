import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/stats_context.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';

export 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';

/// Le reste à payer d'une devise : un **stock** à l'instant, pas une période.
class ExpenseStatsBacklogLine extends Equatable {
  final String currency;
  final ExpenseStatsTally tally;

  const ExpenseStatsBacklogLine({required this.currency, required this.tally});

  @override
  List<Object?> get props => [currency, tally];
}

/// La dépense approuvée qui attend son décaissement depuis le plus longtemps.
class ExpenseStatsOldestApproved extends Equatable {
  final String expenseId;
  final String? expenseNumber;
  final DateTime expenseDate;
  final int amount;
  final String currency;

  const ExpenseStatsOldestApproved({
    required this.expenseId,
    required this.expenseNumber,
    required this.expenseDate,
    required this.amount,
    required this.currency,
  });

  @override
  List<Object?> get props => [
    expenseId,
    expenseNumber,
    expenseDate,
    amount,
    currency,
  ];
}

/// Dépenses Tableau de bord, telles que le serveur les a comptées
/// (`GET /expense-stats/dashboard`) : **rien n'y est ajouté sur la tablette**,
/// et rien n'y est converti d'une devise à l'autre.
class ExpenseStatsDashboard extends Equatable {
  /// La fenêtre comptée, **telle que le serveur l'a bornée**, et l'heure du
  /// calcul (`generatedAt`).
  final StatsContext context;

  /// L'année scolaire retenue par le serveur, `null` si l'école n'en a pas.
  final String? academicYearId;

  /// Le jour à Kinshasa au moment du calcul : une clé de série plus grande
  /// est future.
  final DateTime today;

  /// Le grain de la série (`day`, `week` ou `month`), annoncé par le serveur.
  final String granularity;

  /// CDF puis USD, toujours présents ; une autre devise ensuite, si une
  /// dépense de la fenêtre la porte.
  final List<ExpenseStatsCurrencyBlock> currencies;

  /// Toutes les dépenses `APPROVED` de l'école à l'instant, toutes dates
  /// confondues, hors dépôts en banque. CDF puis USD, à zéro plutôt qu'absents.
  final List<ExpenseStatsBacklogLine> backlog;
  final ExpenseStatsOldestApproved? oldestApproved;

  /// Déclarations à viser / signalées, à l'instant, toutes dates.
  final int toVisa;
  final int flagged;

  const ExpenseStatsDashboard({
    required this.context,
    required this.academicYearId,
    required this.today,
    required this.granularity,
    required this.currencies,
    required this.backlog,
    required this.oldestApproved,
    required this.toVisa,
    required this.flagged,
  });

  /// Rien n'a bougé sur la fenêtre, dans aucune devise — ni dépense, ni
  /// demande en attente, ni dépôt en banque.
  bool get isEmpty => currencies.every((block) => block.isQuiet);

  bool get hasBacklog => backlog.any((line) => line.tally.count > 0);

  @override
  List<Object?> get props => [
    context,
    academicYearId,
    today,
    granularity,
    currencies,
    backlog,
    oldestApproved,
    toVisa,
    flagged,
  ];
}
