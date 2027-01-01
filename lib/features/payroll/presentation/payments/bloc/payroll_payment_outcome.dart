import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';

/// Ce qu'un geste a donné. [sending] : écrit, sans réponse du serveur — ce
/// n'est pas un refus.
enum PayrollOutcomeKind { done, sending, refused, failed }

class PayrollPaymentOutcome extends Equatable {
  final PayrollOutcomeKind kind;

  /// La règle refusée ici, avant l'envoi.
  final PayrollPaymentRule? rule;
  final PayrollRule? payrollRule;

  /// Le code du serveur, sur un refus venu de lui.
  final String? code;

  /// Les agents en cause, en minuscules.
  final Set<String> staffMemberIds;

  /// L'identifiant écrit : le paiement, l'arriéré ou le geste.
  final String? id;

  const PayrollPaymentOutcome(
    this.kind, {
    this.rule,
    this.payrollRule,
    this.code,
    this.staffMemberIds = const {},
    this.id,
  });

  const PayrollPaymentOutcome.done([this.id])
    : kind = PayrollOutcomeKind.done,
      rule = null,
      payrollRule = null,
      code = null,
      staffMemberIds = const {};

  const PayrollPaymentOutcome.sending([this.id])
    : kind = PayrollOutcomeKind.sending,
      rule = null,
      payrollRule = null,
      code = null,
      staffMemberIds = const {};

  factory PayrollPaymentOutcome.of(Failure failure) => switch (failure) {
    PayrollPaymentRuleFailure(:final rule, :final staffMemberIds) =>
      PayrollPaymentOutcome(
        PayrollOutcomeKind.refused,
        rule: rule,
        staffMemberIds: staffMemberIds,
      ),
    PayrollRuleFailure(:final rule) => PayrollPaymentOutcome(
      PayrollOutcomeKind.refused,
      payrollRule: rule,
    ),
    _ => const PayrollPaymentOutcome(PayrollOutcomeKind.failed),
  };

  /// Écrit sur la tablette, accusé ou non.
  bool get isWritten =>
      kind == PayrollOutcomeKind.done || kind == PayrollOutcomeKind.sending;

  PayrollPaymentOutcome withId(String? id) => PayrollPaymentOutcome(
    kind,
    rule: rule,
    payrollRule: payrollRule,
    code: code,
    staffMemberIds: staffMemberIds,
    id: id,
  );

  @override
  List<Object?> get props => [
    kind,
    rule,
    payrollRule,
    code,
    staffMemberIds,
    id,
  ];
}
