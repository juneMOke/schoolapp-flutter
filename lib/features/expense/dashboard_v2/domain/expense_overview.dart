import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/entities/stats_context.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_money.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_todo.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';

/// La réponse de `GET /expense-stats/overview` : tout le Tableau de bord, en
/// centimes et par devise, jamais converti. La tablette n'y ajoute rien.
class ExpenseOverview extends Equatable {
  final StatsContext context;
  final String? academicYearId;

  /// Le jour de l'école, choisi par le serveur.
  final DateTime today;

  /// Sans `hr.pay.read`, les salaires ne sont dans aucun chiffre.
  final bool salariesVisible;

  /// CDF puis USD, toujours présents.
  final List<ExpenseOverviewCurrency> currencies;
  final ExpenseOverviewToDate toDate;
  final List<ExpenseOverviewTodo> todo;
  final ExpenseOverviewBenchmarks benchmarks;

  /// Une réponse gardée, montrée faute de réseau.
  final bool fromCache;

  const ExpenseOverview({
    required this.context,
    required this.academicYearId,
    required this.today,
    required this.salariesVisible,
    required this.currencies,
    required this.toDate,
    required this.todo,
    required this.benchmarks,
    this.fromCache = false,
  });

  ExpenseOverview cached() => ExpenseOverview(
    context: context,
    academicYearId: academicYearId,
    today: today,
    salariesVisible: salariesVisible,
    currencies: currencies,
    toDate: toDate,
    todo: todo,
    benchmarks: benchmarks,
    fromCache: true,
  );

  ExpenseOverviewCurrency? of(String currency) =>
      currencies.where((c) => c.currency == currency).firstOrNull;

  int get disbursedCount =>
      currencies.fold(0, (sum, c) => sum + c.disbursed.count);

  /// Rien sur la période, rien en attente : l'école n'a encore rien saisi.
  bool get isEmpty =>
      todo.isEmpty &&
      toDate.isZero &&
      currencies.every(
        (c) =>
            c.disbursed.isZero &&
            c.series.every(
              (b) => b.committed == 0 && (b.previousYear ?? 0) == 0,
            ),
      );

  @override
  List<Object?> get props => [
    context,
    academicYearId,
    today,
    salariesVisible,
    currencies,
    toDate,
    todo,
    benchmarks,
    fromCache,
  ];
}

/// Une devise : son décaissé, sa tendance, ses barres et ses découpages. Les
/// trois découpages retombent chacun sur [disbursed].
class ExpenseOverviewCurrency extends Equatable {
  final String currency;
  final ExpenseStatsTally disbursed;
  final ExpenseStatsTally? ofWhichSalaries;

  /// Sur les frais de fonctionnement seuls : la paie de l'an dernier n'est
  /// pas dans l'historique.
  final ExpenseStatsTrend trend;
  final List<ExpenseOverviewBucket> series;
  final List<ExpenseOverviewFamily> families;
  final List<ExpenseOverviewSource> sources;

  /// La part de « Divers » dans le fonctionnement, en pour cent.
  final int miscSharePercent;

  const ExpenseOverviewCurrency({
    required this.currency,
    required this.disbursed,
    required this.ofWhichSalaries,
    required this.trend,
    required this.series,
    required this.families,
    required this.sources,
    required this.miscSharePercent,
  });

  int get committed => series.fold(0, (sum, b) => sum + b.committed);

  bool get hasPreviousYear => series.any((b) => b.previousYear != null);

  ExpenseOverviewSource? source(ExpenseFundingSource source) =>
      sources.where((s) => s.source == source).firstOrNull;

  @override
  List<Object?> get props => [
    currency,
    disbursed,
    ofWhichSalaries,
    trend,
    series,
    families,
    sources,
    miscSharePercent,
  ];
}

/// Une barre : `AAAA-MM`, ou `AAAA-MM-JJ` (un jour, ou le premier d'une
/// tranche de sept).
class ExpenseOverviewBucket extends Equatable {
  final String key;
  final int disbursed;
  final int? ofWhichSalaries;

  /// Approuvé, pas encore payé.
  final int committed;

  /// Le même mois, un an plus tôt ; `null` = pas d'historique.
  final int? previousYear;
  final bool current;

  const ExpenseOverviewBucket({
    required this.key,
    required this.disbursed,
    required this.ofWhichSalaries,
    required this.committed,
    required this.previousYear,
    required this.current,
  });

  /// Les frais de fonctionnement, comparables à l'an dernier.
  int get operating => disbursed - (ofWhichSalaries ?? 0);

  int get total => disbursed + committed;

  @override
  List<Object?> get props => [
    key,
    disbursed,
    ofWhichSalaries,
    committed,
    previousYear,
    current,
  ];
}

/// Une famille de charges et ses rubriques. Les salaires n'en ont pas.
class ExpenseOverviewFamily extends Equatable {
  static const salariesCode = 'SALARIES';

  final String code;
  final String label;
  final String? accounts;
  final ExpenseStatsTally tally;
  final int sharePercent;
  final List<ExpenseStatsTypeShare> types;

  const ExpenseOverviewFamily({
    required this.code,
    required this.label,
    required this.accounts,
    required this.tally,
    required this.sharePercent,
    required this.types,
  });

  bool get isSalaries => code == salariesCode;

  @override
  List<Object?> get props => [
    code,
    label,
    accounts,
    tally,
    sharePercent,
    types,
  ];
}

class ExpenseOverviewSource extends Equatable {
  final ExpenseFundingSource source;
  final ExpenseStatsTally tally;

  const ExpenseOverviewSource({required this.source, required this.tally});

  @override
  List<Object?> get props => [source, tally];
}
