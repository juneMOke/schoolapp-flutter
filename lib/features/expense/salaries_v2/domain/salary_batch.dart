import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';

import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';

/// Un versement en lot (R6) : un mode, une référence, un versement par agent.
/// Jamais en espèces — chacun y signe. Chacun reçoit la **part décidée du
/// mois**, jamais sa part différée.
class SalaryBatch {
  final SalaryOrder order;
  final PayoutMode mode;

  /// Ceux que le lot paie.
  final List<SalaryAgent> ready;

  /// Ceux dont les coordonnées manquent : ils se paient un par un.
  final List<SalaryAgent> incomplete;

  const SalaryBatch._(this.order, this.mode, this.ready, this.incomplete);

  static const List<PayoutMode> modes = [
    PayoutMode.mobileMoney,
    PayoutMode.bank,
  ];

  factory SalaryBatch.of(SalaryOrder order, PayoutMode mode) {
    final ready = <SalaryAgent>[];
    final incomplete = <SalaryAgent>[];
    if (order.isValidated && modes.contains(mode)) {
      for (final agent in order.agents) {
        if (agent.mode != mode || agent.isLegacy) continue;
        if (agent.settlement.plannedRemainingInCents <= 0) continue;
        // La même règle que le dépôt, avec une référence bien formée : il ne
        // reste à juger que les coordonnées.
        final refusal = DisbursePayrollUseCase.refusalOf(
          order.view,
          _draft(order, agent, mode, '000000', null),
        );
        (refusal == null ? ready : incomplete).add(agent);
      }
    }
    return SalaryBatch._(order, mode, ready, incomplete);
  }

  int get count => ready.length + incomplete.length;

  Map<String, int> get amounts {
    final result = <String, int>{};
    for (final agent in ready) {
      result[agent.currency] =
          (result[agent.currency] ?? 0) +
          agent.settlement.plannedRemainingInCents;
    }
    return result;
  }

  static bool isReference(String text) =>
      text.trim().length >= DisbursePayrollUseCase.minReferenceLength;

  List<PayrollDisbursementDraft> drafts({
    required String reference,
    required String batchId,
  }) => [
    for (final agent in ready) _draft(order, agent, mode, reference, batchId),
  ];

  static PayrollDisbursementDraft _draft(
    SalaryOrder order,
    SalaryAgent agent,
    PayoutMode mode,
    String reference,
    String? batchId,
  ) {
    final last = agent.settlement.last;
    final profile = agent.profile;
    // Tout du profil, ou tout du dernier versement : jamais l'opérateur de
    // l'un avec le numéro de l'autre.
    final mobile = profile.operator != null && profile.payoutPhone != null;
    final bank = profile.bankName != null;
    return PayrollDisbursementDraft(
      month: order.month,
      staffMemberId: agent.id,
      validationGestureId: order.view.header?.validationGestureId ?? '',
      amount: Money(agent.settlement.plannedRemainingInCents, agent.currency),
      netInCents: agent.netInCents,
      mode: mode,
      operator: mobile ? profile.operator : last?.operator,
      payoutPhone: mobile ? profile.payoutPhone : last?.payoutPhone,
      bankName: bank ? profile.bankName : last?.bankName,
      bankAccount: bank ? profile.bankAccount : last?.bankAccount,
      reference: reference,
      batchId: batchId,
    );
  }
}
