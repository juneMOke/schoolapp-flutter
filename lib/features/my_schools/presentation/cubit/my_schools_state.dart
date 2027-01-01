part of 'my_schools_cubit.dart';

class MySchoolsState extends Equatable {
  final Dated<MySchools>? schools;

  /// Les chiffres du mois, pour le nombre de points de chaque école.
  final Dated<SchoolsDashboard>? dashboard;

  /// La période que la page demande, et les chiffres de tout autre choix
  /// que « ce mois, toutes les provinces ».
  final CollectionPeriod period;

  /// La province éducationnelle que l'équipe regarde ; `null` = toutes.
  final String? province;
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
    this.province,
    this.otherPeriod,
    this.figuresFailure,
    this.isLoading = false,
    this.failure,
    this.enteringId,
  });

  List<MySchool> get all => schools?.value.schools ?? const [];

  /// Les chiffres de la période demandée ; `null` tant qu'ils manquent.
  Dated<SchoolsDashboard>? get figures => _isDefault ? dashboard : otherPeriod;

  bool get _isDefault =>
      period == CollectionPeriod.currentMonth && province == null;

  /// Le nombre de points d'une école, ou `null` s'il n'est pas connu.
  int? todoOf(String schoolId) =>
      dashboard?.value.byId(schoolId)?.issues.length;

  MySchoolsState copyWith({
    Dated<MySchools>? schools,
    Dated<SchoolsDashboard>? dashboard,
    CollectionPeriod? period,
    String? Function()? province,
    Dated<SchoolsDashboard>? Function()? otherPeriod,
    Failure? Function()? figuresFailure,
    bool? isLoading,
    Failure? Function()? failure,
    String? Function()? enteringId,
  }) => MySchoolsState(
    schools: schools ?? this.schools,
    dashboard: dashboard ?? this.dashboard,
    period: period ?? this.period,
    province: province == null ? this.province : province(),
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
    province,
    otherPeriod,
    figuresFailure,
    isLoading,
    failure,
    enteringId,
  ];
}
