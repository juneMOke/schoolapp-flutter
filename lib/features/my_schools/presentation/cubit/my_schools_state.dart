part of 'my_schools_cubit.dart';

class MySchoolsState extends Equatable {
  final Dated<MySchools>? schools;

  /// Les chiffres du mois, pour le nombre de points de chaque école.
  final Dated<SchoolsDashboard>? dashboard;

  /// La période que la page demande, et les chiffres d'une période autre que le
  /// mois en cours.
  final CollectionPeriod period;
  final Dated<SchoolsDashboard>? otherPeriod;

  /// Pourquoi les chiffres de [period] manquent.
  final Failure? figuresFailure;
  final bool isLoading;
  final Failure? failure;

  /// L'école qui s'ouvre ; une à la fois.
  final String? enteringId;

  const MySchoolsState({
    this.schools,
    this.dashboard,
    this.period = CollectionPeriod.currentMonth,
    this.otherPeriod,
    this.figuresFailure,
    this.isLoading = false,
    this.failure,
    this.enteringId,
  });

  List<MySchool> get all => schools?.value.schools ?? const [];

  /// Les chiffres de la période demandée ; `null` tant qu'ils manquent.
  Dated<SchoolsDashboard>? get figures =>
      period == CollectionPeriod.currentMonth ? dashboard : otherPeriod;

  /// Le nombre de points d'une école, ou `null` s'il n'est pas connu.
  int? todoOf(String schoolId) =>
      dashboard?.value.byId(schoolId)?.issues.length;

  MySchoolsState copyWith({
    Dated<MySchools>? schools,
    Dated<SchoolsDashboard>? dashboard,
    CollectionPeriod? period,
    Dated<SchoolsDashboard>? Function()? otherPeriod,
    Failure? Function()? figuresFailure,
    bool? isLoading,
    Failure? Function()? failure,
    String? Function()? enteringId,
  }) => MySchoolsState(
    schools: schools ?? this.schools,
    dashboard: dashboard ?? this.dashboard,
    period: period ?? this.period,
    otherPeriod: otherPeriod == null ? this.otherPeriod : otherPeriod(),
    figuresFailure: figuresFailure == null
        ? this.figuresFailure
        : figuresFailure(),
    isLoading: isLoading ?? this.isLoading,
    failure: failure == null ? this.failure : failure(),
    enteringId: enteringId == null ? this.enteringId : enteringId(),
  );

  @override
  List<Object?> get props => [
    schools,
    dashboard,
    period,
    otherPeriod,
    figuresFailure,
    isLoading,
    failure,
    enteringId,
  ];
}
