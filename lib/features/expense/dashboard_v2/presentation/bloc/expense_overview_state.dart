part of 'expense_overview_cubit.dart';

class ExpenseOverviewState extends Equatable {
  final ExpenseRegisterPeriod period;

  /// « Cumulé » au lieu de « Par mois », sur l'année seulement.
  final bool cumulative;
  final DateTime today;

  /// Une lecture est en cours ; les chiffres d'avant restent affichés.
  final bool busy;
  final ExpenseOverview? overview;

  /// La période à laquelle [overview] répond.
  final ExpenseRegisterPeriod? answered;

  /// Avec [overview] : la dernière lecture a échoué, ces chiffres datent.
  final Failure? failure;

  /// Ce que la tablette sait : le taux du jour, la rentrée, les rubriques.
  final ExpenseRegisterSnapshot local;

  const ExpenseOverviewState({
    required this.period,
    required this.today,
    this.cumulative = false,
    this.busy = false,
    this.overview,
    this.answered,
    this.failure,
    this.local = ExpenseRegisterSnapshot.empty,
  });

  bool get isYear => period.scope == ExpenseRegisterScope.year;

  /// La fenêtre du serveur dès qu'il a répondu, sinon celle de la tablette.
  ExpenseDateRange? get range {
    final context = busy ? null : overview?.context;
    return context == null
        ? period.rangeOf(today: today, yearStart: local.yearStart)
        : ExpenseDateRange(from: context.periodStart, to: context.periodEnd);
  }

  ExpenseOverviewState copyWith({
    ExpenseRegisterPeriod? period,
    bool? cumulative,
    DateTime? today,
    bool? busy,
    ExpenseOverview? overview,
    ExpenseRegisterPeriod? answered,
    Failure? failure,
    ExpenseRegisterSnapshot? local,
    bool clearOverview = false,
    bool clearFailure = false,
  }) => ExpenseOverviewState(
    period: period ?? this.period,
    cumulative: cumulative ?? this.cumulative,
    today: today ?? this.today,
    busy: busy ?? this.busy,
    overview: clearOverview ? null : overview ?? this.overview,
    answered: clearOverview ? null : answered ?? this.answered,
    failure: clearFailure ? null : failure ?? this.failure,
    local: local ?? this.local,
  );

  @override
  List<Object?> get props => [
    period,
    cumulative,
    today,
    busy,
    overview,
    answered,
    failure,
    local,
  ];
}
