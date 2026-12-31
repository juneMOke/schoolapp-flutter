import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_advance_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_reconciliation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';

/// Une journée du journal des décaissements.
class SalaryFlowDay {
  final DateTime day;
  final List<SalaryFlow> flows;

  const SalaryFlowDay(this.day, this.flows);

  Map<String, int> get totals => SalaryFlow.totalsOf(flows);
  Map<String, int> get cash =>
      SalaryFlow.totalsOf(flows.where((f) => f.mode == PayoutMode.cash));
}

/// Tout ce que la page affiche, composé en une fois sur la Paie de la
/// tablette. Les montants restent par devise, jamais additionnés entre elles.
class SalariesView {
  /// Du mois le plus récent au plus ancien.
  final List<SalaryOrder> orders;
  final List<SalaryFlow> flows;
  final List<SalaryAdvanceFlow> advances;
  final DateTime today;

  /// Les paiements validés, pas encore tout versés : la seule voie par où un
  /// salaire du circuit sort de la caisse.
  final List<PayrollPaymentEntry> payments;

  /// Les mois dont l'argent passe par un paiement : leur carte ne verse plus.
  final Set<String> _circuitMonths;

  const SalariesView({
    required this.orders,
    required this.flows,
    required this.advances,
    required this.today,
    this.payments = const [],
    Set<String> circuitMonths = const {},
  }) : _circuitMonths = circuitMonths;

  factory SalariesView.of(
    PayrollSnapshot snapshot,
    DateTime today, {
    PayrollPaymentBook book = PayrollPaymentBook.empty,
  }) {
    final month =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}';
    final orders = [
      for (final view in PayrollLedger.history(snapshot, month))
        if (view.payable.isNotEmpty) SalaryOrder.of(snapshot, view),
    ];
    final ledger = PayrollPaymentLedger(snapshot, book);
    return SalariesView(
      today: today,
      orders: orders,
      payments: [
        for (final payment in book.payments)
          if (PayrollPaymentEntry.of(payment, ledger) case final entry
              when !payment.isDeleted &&
                  entry.status == PayrollPaymentStatus.approved)
            entry,
      ],
      circuitMonths: {
        for (final order in orders)
          if (snapshot.settings.payments.circuitRequired ||
              ledger.book.payments.any(
                (p) =>
                    !p.isDeleted &&
                    (p.status.isInForce || p.status.reserves) &&
                    p.lines.any(
                      (line) => line.items.any(
                        (item) =>
                            item.source == PayrollItemSource.payroll &&
                            item.key == order.month,
                      ),
                    ),
              ))
            order.month,
      },
      flows: SalaryFlow.of(snapshot, book),
      advances: SalaryAdvanceFlow.of(snapshot),
    );
  }

  SalaryOrder? order(String month) {
    for (final order in orders) {
      if (order.month == month) return order;
    }
    return null;
  }

  // ── Tuiles (R2, R7, R8) ───────────────────────────────────────────────

  /// Ce mois se verse encore d'ici ? Non dès qu'un paiement s'en charge.
  bool paysDirectly(SalaryOrder order) =>
      order.isOpen && !_circuitMonths.contains(order.month);

  /// Les ordres encore montrés : ceux que nul paiement ne remplace.
  List<SalaryOrder> get cards => [
    for (final order in orders)
      if (!_circuitMonths.contains(order.month)) order,
  ];

  List<SalaryOrder> get open => [
    for (final order in cards)
      if (order.isOpen) order,
  ];

  Map<String, int> get remaining => _add([
    for (final order in open) order.remaining,
    for (final payment in payments)
      {payment.currency: payment.remainingInCents},
  ]);

  int get priorityCount => open.fold(0, (sum, o) => sum + o.priorityCount);

  /// Des agents, pas des lignes : dû sur deux mois, un agent compte une fois.
  int get unsettledAgents => {
    for (final order in open)
      for (final agent in order.agents)
        if (agent.remainingInCents > 0) agent.id.toLowerCase(),
    for (final payment in payments)
      for (final line in payment.lines)
        if (line.remainingInCents > 0) line.staffMemberId.toLowerCase(),
  }.length;

  String? get oldestOpenMonth => [
    for (final order in open) order.month,
    for (final payment in payments) ?payment.month,
  ].fold(null, (a, b) => a == null || b.compareTo(a) < 0 ? b : a);

  /// Le livre en préparation : pas encore un ordre, rien n'est dû.
  Map<String, int> get inPreparation => _add(
    orders
        .where((o) => o.status == SalaryOrderStatus.awaitingHr)
        .map((o) => o.net),
  );

  Iterable<SalaryFlow> get monthFlows => flows.where(
    (f) => f.day.year == today.year && f.day.month == today.month,
  );

  Iterable<SalaryFlow> monthFlowsIn(PayoutMode mode) =>
      monthFlows.where((f) => f.mode == mode);

  /// Ce que la caisse a sorti aujourd'hui, à rapprocher du comptage.
  Iterable<SalaryFlow> cashToday([SalaryFlowKind? kind]) => flows.where(
    (f) =>
        f.day == today &&
        f.mode == PayoutMode.cash &&
        (kind == null || f.kind == kind),
  );

  Iterable<SalaryAdvanceFlow> get ongoingAdvances =>
      advances.where((a) => a.advance.isOngoing);

  Map<String, int> get advancesToWithhold => _add([
    for (final a in ongoingAdvances)
      {a.advance.amount.currency: a.advance.remainingInCents},
  ]);

  List<SalaryReconciliation> get reconciliations => [
    for (final order in orders) ...SalaryReconciliation.of(order),
  ];

  // ── Journal ───────────────────────────────────────────────────────────

  /// Les sorties de la période et de la nature demandées, tous modes : ce que
  /// comptent les pastilles de mode.
  List<SalaryFlow> inPeriod(
    SalariesQuestion question, {
    required DateTime? yearStart,
    required String Function(String id) nameOf,
  }) {
    final range = question.period.rangeOf(today: today, yearStart: yearStart);
    final wanted = SearchNormalizationHelper.normalize(question.search);
    return [
      for (final flow in flows)
        if ((range == null ||
                (!flow.day.isBefore(range.from) &&
                    !flow.day.isAfter(range.to))) &&
            (question.kind == null || flow.kind == question.kind) &&
            (wanted.isEmpty ||
                SearchNormalizationHelper.normalize(
                  nameOf(flow.staffMemberId),
                ).contains(wanted)))
          flow,
    ];
  }

  static List<SalaryFlowDay> daysOf(Iterable<SalaryFlow> flows) {
    final byDay = <DateTime, List<SalaryFlow>>{};
    for (final flow in flows) {
      (byDay[flow.day] ??= []).add(flow);
    }
    return [for (final e in byDay.entries) SalaryFlowDay(e.key, e.value)];
  }

  static Map<String, int> _add(Iterable<Map<String, int>> parts) {
    final result = <String, int>{};
    for (final part in parts) {
      part.forEach((currency, cents) {
        result[currency] = (result[currency] ?? 0) + cents;
      });
    }
    return result;
  }
}
