import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';

/// Les quatre étapes de la paie d'un mois.
enum PayrollCircuitStep { attendance, prepared, validated, paid }

/// Une étape, son instant ISO quand le serveur l'a daté.
typedef PayrollStepState = ({PayrollCircuitStep step, bool done, String? at});

/// Où va le brut : le net, puis chaque retenue.
enum PayrollCostPart { net, absence, advances, legal, childcare, custom }

typedef PayrollCostShare = ({PayrollCostPart part, int cents, int percent});

/// Un mois où un agent est créancier de l'école.
typedef PayrollDebtMonth = ({
  String month,
  int cents,
  bool prioritized,

  /// `null` : le reste d'une paie validée.
  ManualArrearNature? nature,
});

/// Ce que l'école doit à un agent dans une devise.
class PayrollDebt extends Equatable {
  final String staffMemberId;
  final String fullName;
  final String currency;
  final int cents;

  /// Du plus ancien au plus récent.
  final List<PayrollDebtMonth> months;

  const PayrollDebt({
    required this.staffMemberId,
    required this.fullName,
    required this.currency,
    required this.cents,
    required this.months,
  });

  @override
  List<Object?> get props => [staffMemberId, fullName, currency, cents, months];
}

/// Ce que l'écran lit dans la réponse du serveur. Rien n'est recalculé : on
/// range, on additionne ce qui est servi, dans une même devise.
abstract final class PayrollDashboardReading {
  static const int chartMonths = 6;

  /// Les étapes, dans l'ordre. Une étape franchie entraîne celles d'avant :
  /// un mois hors année scolaire se valide sans clôture de pointage.
  static List<PayrollStepState> steps(PayrollDashboard dashboard) {
    final circuit = dashboard.circuit;
    final validated = dashboard.isValidated;
    final paid = circuit == null
        ? _shownMonth(dashboard)?.isFullyPaid ?? false
        : circuit.settledAt != null;
    final submitted =
        validated || dashboard.status == PayrollMonthStatus.submitted;
    return [
      (
        step: PayrollCircuitStep.attendance,
        done: submitted || circuit?.attendanceClosedAt != null,
        at: circuit?.attendanceClosedAt,
      ),
      (
        step: PayrollCircuitStep.prepared,
        done: submitted,
        at: circuit?.submittedAt,
      ),
      (
        step: PayrollCircuitStep.validated,
        done: validated,
        at: circuit?.validatedAt ?? dashboard.validatedAt,
      ),
      (
        step: PayrollCircuitStep.paid,
        done: validated && paid,
        at: circuit?.settledAt,
      ),
    ];
  }

  /// La première étape à franchir ; `null` : paie terminée.
  static PayrollCircuitStep? currentStep(List<PayrollStepState> steps) {
    for (final state in steps) {
      if (!state.done) return state.step;
    }
    return null;
  }

  static PayrollDashboardMonth? _shownMonth(PayrollDashboard dashboard) {
    for (final month in dashboard.months) {
      if (month.month == dashboard.month) return month;
    }
    return null;
  }

  /// Le pointage du mois est-il encore ouvert ? `false` quand le serveur ne le
  /// dit pas : on n'invente pas une attente.
  static bool awaitsAttendance(PayrollDashboard dashboard) =>
      dashboard.circuit != null &&
      !dashboard.isValidated &&
      dashboard.circuit!.attendanceClosedAt == null;

  /// Les paiements du mois qui attendent la direction, dans une devise.
  static int awaitingApproval(PayrollDashboard dashboard, String currency) =>
      dashboard.payments
          .where(
            (tally) =>
                tally.currency == currency &&
                tally.status == PayrollPaymentStatus.submitted,
          )
          .fold(0, (sum, tally) => sum + tally.count);

  /// Les parts non nulles du brut, le net d'abord.
  static List<PayrollCostShare> costShares(PayrollDashboardForecast forecast) {
    final cents = {
      PayrollCostPart.net: forecast.netInCents,
      PayrollCostPart.absence: forecast.absenceInCents,
      PayrollCostPart.advances: forecast.advancesInCents,
      PayrollCostPart.legal: forecast.legalInCents,
      PayrollCostPart.childcare: forecast.childcareInCents,
      PayrollCostPart.custom: forecast.customDeductionsInCents,
    };
    return [
      for (final MapEntry(key: part, value: amount) in cents.entries)
        if (amount > 0)
          (
            part: part,
            cents: amount,
            percent: percentOf(amount, forecast.grossInCents),
          ),
    ];
  }

  /// Un pourcentage entier ; 0 sans total.
  static int percentOf(int part, int total) =>
      total <= 0 ? 0 : (part * 100 / total).round();

  /// Une ligne dans une devise se lit sous cette devise ; dans une devise sans
  /// section (personne n'y est payé ce mois), sous toutes.
  static bool shows(
    PayrollDashboard dashboard,
    String shown,
    String currency,
  ) =>
      currency == shown ||
      dashboard.currencies.every((section) => section.currency != currency);

  static List<PayrollDashboardAdvance> advances(
    PayrollDashboard dashboard,
    String currency,
  ) =>
      [
        for (final advance in dashboard.advances)
          if (shows(dashboard, currency, advance.currency)) advance,
      ]..sort((a, b) {
        final ongoing = (a.phase.isOngoing ? 0 : 1).compareTo(
          b.phase.isOngoing ? 0 : 1,
        );
        if (ongoing != 0) return ongoing;
        final left = b.remainingInCents.compareTo(a.remainingInCents);
        return left != 0 ? left : a.fullName.compareTo(b.fullName);
      });

  /// La dette de l'école, du plus grand dû au plus petit.
  static List<PayrollDebt> debts(PayrollDashboard dashboard, String currency) {
    final debts = <PayrollDebt>[];
    for (final agent in dashboard.arrears) {
      final currencies = {
        for (final due in agent.dues) due.currency,
        for (final due in agent.manualDues) due.currency,
      };
      for (final code in currencies) {
        if (!shows(dashboard, currency, code)) continue;
        final cents = agent.dueIn(code);
        if (cents <= 0) continue;
        debts.add(
          PayrollDebt(
            staffMemberId: agent.staffMemberId,
            fullName: agent.fullName,
            currency: code,
            cents: cents,
            months: _monthsOf(agent, code),
          ),
        );
      }
    }
    return debts..sort((a, b) {
      final code = a.currency == b.currency
          ? 0
          : a.currency == currency
          ? -1
          : b.currency == currency
          ? 1
          : a.currency.compareTo(b.currency);
      if (code != 0) return code;
      final due = b.cents.compareTo(a.cents);
      return due != 0 ? due : a.fullName.compareTo(b.fullName);
    });
  }

  static List<PayrollDebtMonth> _monthsOf(
    PayrollDashboardArrears agent,
    String currency,
  ) =>
      <PayrollDebtMonth>[
        for (final due in agent.dues)
          if (due.currency == currency)
            (
              month: due.month,
              cents: due.dueInCents,
              prioritized: due.prioritized,
              nature: null,
            ),
        for (final due in agent.manualDues)
          if (due.currency == currency)
            (
              month: due.originMonth,
              cents: due.dueInCents,
              prioritized: false,
              nature: due.nature,
            ),
      ]..sort((a, b) {
        final month = a.month.compareTo(b.month);
        if (month != 0) return month;
        // Dans un même mois, la paie avant l'arriéré créé à la main (§3.3).
        return (a.nature == null ? 0 : 1).compareTo(b.nature == null ? 0 : 1);
      });

  /// Les colonnes du graphique : six mois tenus, le mois affiché parmi eux.
  /// [known] : ce que cette visite a déjà lu, du plus ancien au plus récent.
  static List<PayrollDashboardMonth> chart(
    List<PayrollDashboardMonth> known,
    String shown,
  ) {
    final held = [
      for (final month in known)
        if (month.status != PayrollMonthStatus.none || month.month == shown)
          month,
    ];
    if (held.length <= chartMonths) return held;
    final index = held.indexWhere((month) => month.month == shown);
    var end = held.length;
    if (index >= 0 && index < end - chartMonths) end = index + chartMonths ~/ 2;
    if (end < chartMonths) end = chartMonths;
    return held.sublist(end - chartMonths, end);
  }

  /// [previous] complété de [read] : le serveur ne sert que les mois jusqu'au
  /// mois affiché ; ceux d'après, déjà lus, restent au graphique.
  static List<PayrollDashboardMonth> remember(
    List<PayrollDashboardMonth> previous,
    PayrollDashboard read,
  ) {
    final byMonth = {
      for (final month in previous)
        if (month.month.compareTo(read.month) > 0) month.month: month,
      for (final month in read.months) month.month: month,
    };
    return byMonth.values.toList()..sort((a, b) => a.month.compareTo(b.month));
  }

  /// Le mois tenu juste avant ([direction] négatif) ou après [shown] ; `null`
  /// sans mois. Vers l'avant, un mois pas encore lu s'ouvre jusqu'au mois en
  /// cours : le serveur ne l'a pas encore cité.
  static String? neighbour(
    List<PayrollDashboardMonth> known,
    String shown,
    int direction, {
    required String currentMonth,
  }) {
    final held = [
      for (final month in known)
        if (month.status != PayrollMonthStatus.none) month.month,
    ];
    if (direction < 0) {
      return held.where((month) => month.compareTo(shown) < 0).lastOrNull;
    }
    if (shown.compareTo(currentMonth) >= 0) return null;
    return held.where((month) => month.compareTo(shown) > 0).firstOrNull ??
        PayrollMonth.add(shown, 1);
  }
}
