part of 'classes_dash_cubit.dart';

/// Ce que l'écran montre : l'année, le cycle déplié, celui du graphique, et
/// la question du tableau. Les chiffres, eux, viennent de la lecture commune.
class ClassesDashState extends Equatable {
  /// `null` : l'année en cours.
  final String? yearId;
  final List<ClassDashYear> pastYears;

  /// L'effectif de l'an dernier ; `null` : pas de comparaison.
  final int? lastYearStudents;
  final String? openCycle;
  final String? chartCycle;
  final ClassDashQuestion question;

  const ClassesDashState({
    this.yearId,
    this.pastYears = const [],
    this.lastYearStudents,
    this.openCycle,
    this.chartCycle,
    this.question = const ClassDashQuestion(),
  });

  bool get isCurrentYear => yearId == null;

  ClassesDashState copyWith({
    String? Function()? yearId,
    List<ClassDashYear>? pastYears,
    int? Function()? lastYearStudents,
    String? Function()? openCycle,
    String? Function()? chartCycle,
    ClassDashQuestion? question,
  }) => ClassesDashState(
    yearId: yearId == null ? this.yearId : yearId(),
    pastYears: pastYears ?? this.pastYears,
    lastYearStudents: lastYearStudents == null
        ? this.lastYearStudents
        : lastYearStudents(),
    openCycle: openCycle == null ? this.openCycle : openCycle(),
    chartCycle: chartCycle == null ? this.chartCycle : chartCycle(),
    question: question ?? this.question,
  );

  @override
  List<Object?> get props => [
    yearId,
    pastYears,
    lastYearStudents,
    openCycle,
    chartCycle,
    question,
  ];
}
