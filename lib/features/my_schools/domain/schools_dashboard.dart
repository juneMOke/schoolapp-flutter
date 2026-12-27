import 'package:equatable/equatable.dart';

/// Les chiffres de toutes les écoles (`GET /my-schools/dashboard`).
///
/// Partout ici : une rubrique `null` = ce compte n'a pas le droit de la voir
/// (le serveur ne l'envoie pas) ; une valeur `null` DANS une rubrique = pas de
/// valeur, « — » à l'écran.
class SchoolsDashboard extends Equatable {
  final DateTime computedAt;
  final String? academicYear;
  final CollectionPeriod period;
  final DateTime? periodFrom;
  final DateTime? periodTo;
  final Map<String, ThresholdBounds> thresholds;
  final SchoolsTotals totals;
  final List<SchoolFigures> schools;

  const SchoolsDashboard({
    required this.computedAt,
    required this.academicYear,
    required this.period,
    this.periodFrom,
    this.periodTo,
    this.thresholds = const {},
    required this.totals,
    required this.schools,
  });

  SchoolFigures? byId(String id) {
    for (final school in schools) {
      if (school.id == id) return school;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    computedAt,
    academicYear,
    period,
    periodFrom,
    periodTo,
    thresholds,
    totals,
    schools,
  ];
}

/// La période des encaissements — eux seuls la suivent.
enum CollectionPeriod {
  currentMonth('CURRENT_MONTH'),
  previousMonth('PREVIOUS_MONTH'),
  sinceStart('SINCE_START');

  final String wire;
  const CollectionPeriod(this.wire);
}

/// La couleur d'un chiffre, jugée par le serveur — jamais ici.
enum FigureLevel { good, watch, alert }

enum SchoolState { stopped, watch, active }

class ThresholdBounds extends Equatable {
  final num good;
  final num alert;

  const ThresholdBounds({required this.good, required this.alert});

  /// La règle du serveur : bon dès [good], alerte SOUS [alert].
  FigureLevel levelOf(num percent) => percent >= good
      ? FigureLevel.good
      : percent < alert
      ? FigureLevel.alert
      : FigureLevel.watch;

  @override
  List<Object?> get props => [good, alert];
}

/// Un montant dans UNE monnaie. Jamais additionné à une autre.
class MoneyAmount extends Equatable {
  final String currency;
  final int cents;

  const MoneyAmount(this.currency, this.cents);

  @override
  List<Object?> get props => [currency, cents];
}

class CurrencyRate extends Equatable {
  final String currency;
  final int percent;

  const CurrencyRate(this.currency, this.percent);

  @override
  List<Object?> get props => [currency, percent];
}

class SchoolsTotals extends Equatable {
  final int? students;
  final int? studentsSinceStart;
  final int? attendancePercent;
  final int? staff;
  final int? staffPresencePercent;
  final int? openRegisters;
  final int? gradesPercent;
  final int? successPercent;
  final int? incidentsThisMonth;
  final int issues;
  final int urgentIssues;
  final List<MoneyTotals> money;

  const SchoolsTotals({
    this.students,
    this.studentsSinceStart,
    this.attendancePercent,
    this.staff,
    this.staffPresencePercent,
    this.openRegisters,
    this.gradesPercent,
    this.successPercent,
    this.incidentsThisMonth,
    this.issues = 0,
    this.urgentIssues = 0,
    this.money = const [],
  });

  @override
  List<Object?> get props => [
    students,
    studentsSinceStart,
    attendancePercent,
    staff,
    staffPresencePercent,
    openRegisters,
    gradesPercent,
    successPercent,
    incidentsThisMonth,
    issues,
    urgentIssues,
    money,
  ];
}

class MoneyTotals extends Equatable {
  final String currency;
  final int? collected;
  final int? outstanding;
  final int? balance;
  final int? expenses;
  final int? recoveryPercent;

  const MoneyTotals({
    required this.currency,
    this.collected,
    this.outstanding,
    this.balance,
    this.expenses,
    this.recoveryPercent,
  });

  @override
  List<Object?> get props => [
    currency,
    collected,
    outstanding,
    balance,
    expenses,
    recoveryPercent,
  ];
}

class SchoolFigures extends Equatable {
  final String id;
  final SchoolState state;
  final DateTime? computedAt;
  final String? principal;
  final String? phone;
  final List<String> cycles;
  final StudentFigures? students;
  final StaffFigures? staff;
  final RecoveryFigures? recovery;
  final List<MoneyAmount>? collected;
  final List<MoneyAmount>? outstanding;
  final RegisterFigures? registers;
  final List<MoneyAmount>? expenses;
  final PayrollFigures? payroll;
  final ResultFigures? results;
  final IncidentFigures? incidents;
  final List<MonthlyCollection>? monthly;
  final List<SchoolIssue> issues;

  /// Équipe ETEELO seulement.
  final UsageFigures? usage;

  const SchoolFigures({
    required this.id,
    required this.state,
    this.computedAt,
    this.principal,
    this.phone,
    this.cycles = const [],
    this.students,
    this.staff,
    this.recovery,
    this.collected,
    this.outstanding,
    this.registers,
    this.expenses,
    this.payroll,
    this.results,
    this.incidents,
    this.monthly,
    this.issues = const [],
    this.usage,
  });

  @override
  List<Object?> get props => [
    id,
    state,
    computedAt,
    principal,
    phone,
    cycles,
    students,
    staff,
    recovery,
    collected,
    outstanding,
    registers,
    expenses,
    payroll,
    results,
    incidents,
    monthly,
    issues,
    usage,
  ];
}

/// L'effectif et l'assiduité relèvent de deux droits : chacun peut manquer
/// seul.
class StudentFigures extends Equatable {
  final int? count;
  final int? sinceStart;
  final int? attendancePercent;
  final FigureLevel? level;

  const StudentFigures({
    this.count,
    this.sinceStart,
    this.attendancePercent,
    this.level,
  });

  @override
  List<Object?> get props => [count, sinceStart, attendancePercent, level];
}

class StaffFigures extends Equatable {
  final int? count;
  final int? presencePercent;
  final FigureLevel? level;

  const StaffFigures({this.count, this.presencePercent, this.level});

  @override
  List<Object?> get props => [count, presencePercent, level];
}

class RecoveryFigures extends Equatable {
  /// Celui de la monnaie la plus basse.
  final FigureLevel? level;
  final List<CurrencyRate> byCurrency;

  const RecoveryFigures({this.level, required this.byCurrency});

  /// Le taux de la monnaie la moins recouvrée ; `null` si rien n'est échu.
  int? get lowest {
    int? lowest;
    for (final rate in byCurrency) {
      if (lowest == null || rate.percent < lowest) lowest = rate.percent;
    }
    return lowest;
  }

  @override
  List<Object?> get props => [level, byCurrency];
}

class RegisterFigures extends Equatable {
  final DateTime? lastDay;
  final bool isOpen;
  final FigureLevel? level;
  final int open;
  final DateTime? openSince;
  final List<MoneyAmount> balances;

  const RegisterFigures({
    this.lastDay,
    required this.isOpen,
    this.level,
    this.open = 0,
    this.openSince,
    this.balances = const [],
  });

  @override
  List<Object?> get props => [
    lastDay,
    isOpen,
    level,
    open,
    openSince,
    balances,
  ];
}

class PayrollFigures extends Equatable {
  /// Premier jour du mois de paie.
  final DateTime? month;
  final bool isPaid;
  final FigureLevel? level;
  final int unpaidStaff;

  const PayrollFigures({
    this.month,
    required this.isPaid,
    this.level,
    this.unpaidStaff = 0,
  });

  @override
  List<Object?> get props => [month, isPaid, level, unpaidStaff];
}

class ResultFigures extends Equatable {
  final int? gradesPercent;
  final FigureLevel? gradesLevel;
  final String? stage;
  final int? successPercent;
  final FigureLevel? successLevel;
  final String? lastSealedStage;

  const ResultFigures({
    this.gradesPercent,
    this.gradesLevel,
    this.stage,
    this.successPercent,
    this.successLevel,
    this.lastSealedStage,
  });

  @override
  List<Object?> get props => [
    gradesPercent,
    gradesLevel,
    stage,
    successPercent,
    successLevel,
    lastSealedStage,
  ];
}

class IncidentFigures extends Equatable {
  final int month;
  final int open;
  final FigureLevel? level;

  const IncidentFigures({required this.month, required this.open, this.level});

  @override
  List<Object?> get props => [month, open, level];
}

class MonthlyCollection extends Equatable {
  final DateTime month;
  final MoneyAmount amount;

  /// Mois en cours, donc incomplet.
  final bool isCurrent;

  const MonthlyCollection({
    required this.month,
    required this.amount,
    this.isCurrent = false,
  });

  @override
  List<Object?> get props => [month, amount, isCurrent];
}

class UsageFigures extends Equatable {
  final DateTime? lastEntryAt;
  final int idleSchoolDays;
  final FigureLevel? level;

  const UsageFigures({this.lastEntryAt, this.idleSchoolDays = 0, this.level});

  @override
  List<Object?> get props => [lastEntryAt, idleSchoolDays, level];
}

enum IssueCode {
  noActivity,
  seriousIncident,
  registerNotClosed,
  payrollUnpaid,
  lowRecovery,
  expensesToApprove,
  reportCardsReady,
  examGradesLow,
}

enum IssueSeverity { urgent, important, todo }

enum IssueTheme { money, pedagogy, usage }

/// Où régler un point, dans l'école.
enum IssuePage {
  discipline,
  payroll,
  recovery,
  expenses,
  reportCards,
  gradeEntry,
}

enum IssueFilter { seriousOpen, unpaid, pending }

class IssueTarget extends Equatable {
  final IssuePage page;
  final IssueFilter? filter;

  const IssueTarget(this.page, {this.filter});

  @override
  List<Object?> get props => [page, filter];
}

class SchoolIssue extends Equatable {
  final IssueCode code;
  final IssueSeverity severity;
  final IssueTheme theme;
  final Map<String, dynamic> values;

  /// `null` : un constat, sans geste.
  final IssueTarget? target;

  const SchoolIssue({
    required this.code,
    required this.severity,
    required this.theme,
    this.values = const {},
    this.target,
  });

  @override
  List<Object?> get props => [code, severity, theme, values, target];
}
