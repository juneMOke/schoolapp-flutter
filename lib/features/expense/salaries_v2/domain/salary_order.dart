import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Où en est un ordre de paiement (R1) — dérivé, jamais stocké.
enum SalaryOrderStatus {
  /// Le Livre de paie n'est pas validé : montants indicatifs, rien n'est dû.
  awaitingHr,

  /// Validé, rien de sorti.
  toPay,
  ongoing,
  paid,
}

/// Un agent dans l'ordre d'un mois : sa ligne figée, ce qu'il a reçu, et par
/// où il est payé d'habitude.
class SalaryAgent extends Equatable {
  final PayrollLine line;
  final PayrollSettlement settlement;
  final StaffMember? member;
  final StaffPayProfile profile;

  /// La direction a mis cet arriéré en priorité.
  final bool prioritized;

  const SalaryAgent({
    required this.line,
    required this.settlement,
    required this.member,
    required this.profile,
    this.prioritized = false,
  });

  String get id => line.staffMemberId;
  String get name => member?.fullName ?? line.staffMemberId;
  String get currency => line.currency;
  int get netInCents => line.netInCents;

  /// Une ligne figée avant la v2 : payée sans versement enregistré, son reste
  /// n'est pas une dette.
  bool get isLegacy => line.formulaVersion < 2;

  int get paidInCents => isLegacy ? netInCents : settlement.paidInCents;
  int get remainingInCents => isLegacy ? 0 : settlement.remainingInCents;

  PayrollSettlementStatus get status =>
      isLegacy ? PayrollSettlementStatus.settled : settlement.status;

  /// Le mode du dernier versement, sinon celui du profil.
  PayoutMode get mode =>
      settlement.last?.mode ?? profile.preferredMode ?? PayoutMode.cash;

  @override
  List<Object?> get props => [line, settlement, member, profile, prioritized];
}

/// L'ordre de paiement d'un mois (« OP-202608 ») : le Livre de paie, lu du
/// côté de la caisse. Aucun montant ne s'y modifie.
class SalaryOrder {
  final PayrollMonthView view;

  /// Les agents qui ont un net, les arriérés prioritaires d'abord, puis le
  /// plus gros reste.
  final List<SalaryAgent> agents;

  const SalaryOrder._(this.view, this.agents);

  factory SalaryOrder.of(PayrollSnapshot snapshot, PayrollMonthView view) {
    final agents = [
      for (final line in view.payable)
        SalaryAgent(
          line: line,
          settlement: view.settlementOf(line),
          member: snapshot.member(line.staffMemberId),
          profile:
              snapshot.profiles[line.staffMemberId] ??
              StaffPayProfile.empty(line.staffMemberId),
          prioritized: snapshot.arrearsPriorities.contains(
            '${view.month}|${line.staffMemberId}',
          ),
        ),
    ];
    bool urgent(SalaryAgent a) => a.prioritized && a.remainingInCents > 0;
    agents.sort((a, b) {
      if (urgent(a) != urgent(b)) return urgent(a) ? -1 : 1;
      final byRemaining = b.remainingInCents.compareTo(a.remainingInCents);
      if (byRemaining != 0) return byRemaining;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return SalaryOrder._(view, agents);
  }

  /// `YYYY-MM`.
  String get month => view.month;

  /// Un libellé, jamais un numéro que le serveur connaîtrait.
  String get reference => 'OP-${month.replaceAll('-', '')}';

  /// Des montants figés, sur lesquels l'argent peut sortir.
  bool get isValidated => view.canPay;

  SalaryOrderStatus get status {
    if (!isValidated) return SalaryOrderStatus.awaitingHr;
    if (agents.every((a) => a.remainingInCents == 0)) {
      return SalaryOrderStatus.paid;
    }
    return agents.any((a) => a.paidInCents > 0)
        ? SalaryOrderStatus.ongoing
        : SalaryOrderStatus.toPay;
  }

  /// Quelque chose reste à verser.
  bool get isOpen =>
      status == SalaryOrderStatus.toPay || status == SalaryOrderStatus.ongoing;

  Map<String, int> get net => _sum((a) => a.netInCents);
  Map<String, int> get paid => _sum((a) => a.paidInCents);
  Map<String, int> get remaining =>
      isValidated ? _sum((a) => a.remainingInCents) : const {};

  int get settledCount =>
      agents.where((a) => a.status == PayrollSettlementStatus.settled).length;

  int get priorityCount =>
      agents.where((a) => a.prioritized && a.remainingInCents > 0).length;

  List<SalaryAgent> withStatus(PayrollSettlementStatus status) => [
    for (final agent in agents)
      if (agent.status == status) agent,
  ];

  /// La part versée, de 0 à 1, dans [currency].
  double progressIn(String currency) {
    final total = net[currency] ?? 0;
    return total == 0 ? 0 : ((paid[currency] ?? 0) / total).clamp(0, 1);
  }

  /// La répartition du net par mode, en pour cent entiers qui font 100.
  Map<PayoutMode, int> sharesIn(String currency) {
    final amounts = {
      for (final mode in PayoutMode.values)
        mode: agents
            .where((a) => a.currency == currency && a.mode == mode)
            .fold(0, (sum, a) => sum + a.netInCents),
    };
    final total = amounts.values.fold(0, (a, b) => a + b);
    if (total == 0) return const {};
    final shares = amounts.map((mode, v) => MapEntry(mode, v * 100 ~/ total));
    // Les points perdus à l'arrondi vont aux plus gros restes.
    final order = [...PayoutMode.values]
      ..sort(
        (a, b) =>
            (amounts[b]! * 100 % total).compareTo(amounts[a]! * 100 % total),
      );
    var left = 100 - shares.values.fold(0, (a, b) => a + b);
    for (final mode in order) {
      if (left == 0) break;
      shares[mode] = shares[mode]! + 1;
      left--;
    }
    return shares;
  }

  Map<String, int> _sum(int Function(SalaryAgent) of) {
    final result = <String, int>{};
    for (final agent in agents) {
      result[agent.currency] = (result[agent.currency] ?? 0) + of(agent);
    }
    return result;
  }
}
