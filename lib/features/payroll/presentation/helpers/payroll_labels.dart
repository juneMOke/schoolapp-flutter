import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line_parts.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés de la paie, en un seul endroit.
abstract final class PayrollLabels {
  /// La ligne d'assiduité d'un bulletin : « 2 j NJ sur 22 jours ouvrés » en
  /// formule 3, « 20 jrs / 26 » sur une ligne figée avant ; `null` pour un
  /// vacataire à l'heure.
  static ({String label, String value})? attendanceDays(
    AppLocalizations l10n,
    PayrollLineDeductions deductions,
  ) {
    final divisor = deductions.workDaysDivisor;
    if (divisor == null) return null;
    if (deductions.unjustifiedAbsences case final absences?) {
      return (
        label: l10n.payrollPayslipUnjustifiedLabel,
        value: l10n.payrollPayslipAbsenceDaysValue(absences, divisor),
      );
    }
    return (
      label: l10n.payrollPayslipWorkedDays,
      value: l10n.payrollPayslipWorkedDaysValue(
        deductions.workedDays ?? divisor,
        divisor,
      ),
    );
  }

  static String money(int cents, String currency) =>
      MoneyFormat.format(Money(cents, currency));

  /// Des montants groupés par devise, une ligne par devise triée par code —
  /// jamais additionnés entre devises. `—` quand il n'y a rien.
  static List<String> perCurrency(Iterable<(int, String)> amounts) {
    final sums = <String, int>{};
    for (final (cents, currency) in amounts) {
      sums[currency] = (sums[currency] ?? 0) + cents;
    }
    final currencies = sums.keys.toList()..sort();
    return currencies.isEmpty
        ? const ['—']
        : [for (final currency in currencies) money(sums[currency]!, currency)];
  }

  /// « octobre 2026 ».
  static String month(BuildContext context, String month) =>
      PresenceLabels.month(MaterialLocalizations.of(context), month);

  /// « oct. » : le mois seul, abrégé (frise, axe d'un graphique).
  static String monthShort(AppLocalizations l10n, String month) =>
      l10n.payrollMonthShort(int.parse(month.substring(5)).toString());

  /// « 12 oct. 2026 » : l'année toujours dite, pour une dette ou un prêt.
  static String dated(BuildContext context, String iso) {
    final date = DateTime.tryParse(iso)?.toLocal();
    return date == null
        ? iso
        : MaterialLocalizations.of(context).formatShortDate(date);
  }

  /// « jeu. 12 oct. » depuis un jour ou un instant.
  static String day(BuildContext context, String iso) {
    final date = DateTime.tryParse(iso)?.toLocal();
    return date == null
        ? iso
        : MaterialLocalizations.of(context).formatMediumDate(date);
  }

  /// « 12 oct. 2026 à 10:05 ».
  static String moment(BuildContext context, DateTime at) {
    final material = MaterialLocalizations.of(context);
    final local = at.toLocal();
    return AppLocalizations.of(context)!.payrollTbMoment(
      material.formatMediumDate(local),
      material.formatTimeOfDay(
        TimeOfDay.fromDateTime(local),
        alwaysUse24HourFormat: true,
      ),
    );
  }

  /// « 38 h » ou « 3 h 30 ».
  static String hours(AppLocalizations l10n, int minutes) =>
      PresenceLabels.hours(l10n, minutes);

  static String phase(AppLocalizations l10n, PayrollPhase phase) =>
      switch (phase) {
        PayrollPhase.draft => l10n.payrollPhaseDraft,
        PayrollPhase.submitting => l10n.payrollPhaseSubmitting,
        PayrollPhase.submitted => l10n.payrollPhaseSubmitted,
        PayrollPhase.returning => l10n.payrollPhaseReturning,
        PayrollPhase.validating => l10n.payrollPhaseValidating,
        PayrollPhase.validated => l10n.payrollPhaseValidated,
        PayrollPhase.reopening => l10n.payrollPhaseReopening,
        PayrollPhase.paid => l10n.payrollPhasePaid,
      };

  static String mode(AppLocalizations l10n, PayoutMode mode) => switch (mode) {
    PayoutMode.cash => l10n.payrollModeCash,
    PayoutMode.mobileMoney => l10n.payrollModeMobile,
    PayoutMode.bank => l10n.payrollModeBank,
  };

  static String operator(AppLocalizations l10n, MobileMoneyOperator op) =>
      switch (op) {
        MobileMoneyOperator.mpesa => l10n.payrollOperatorMpesa,
        MobileMoneyOperator.orangeMoney => l10n.payrollOperatorOrange,
        MobileMoneyOperator.airtelMoney => l10n.payrollOperatorAirtel,
      };

  static String reason(AppLocalizations l10n, SalaryAdvanceReason reason) =>
      switch (reason) {
        SalaryAdvanceReason.medical => l10n.payrollReasonMedical,
        SalaryAdvanceReason.schooling => l10n.payrollReasonSchooling,
        SalaryAdvanceReason.rent => l10n.payrollReasonRent,
        SalaryAdvanceReason.bereavement => l10n.payrollReasonBereavement,
        SalaryAdvanceReason.transport => l10n.payrollReasonTransport,
        SalaryAdvanceReason.other => l10n.payrollReasonOther,
      };

  static String rule(
    AppLocalizations l10n,
    PayrollRule rule, {
    String? month,
  }) => switch (rule) {
    PayrollRule.notEditable => l10n.payrollRuleNotEditable,
    PayrollRule.wrongPhase => l10n.payrollRuleWrongPhase,
    PayrollRule.previousNotValidated => l10n.payrollBlockerPrevious,
    PayrollRule.attendanceOpen => l10n.payrollBlockerAttendance(month ?? ''),
    PayrollRule.hasDisbursements => l10n.payrollBlockerDisbursed,
    PayrollRule.hasActivePayment => l10n.payrollPaymentsBlockerActive,
    PayrollRule.reasonRequired => l10n.payrollRuleReasonRequired,
    PayrollRule.overtimeNotAllowed => l10n.payrollRuleOvertimeNotAllowed,
    PayrollRule.workedDaysOutOfRange => l10n.payrollRuleWorkedDaysOutOfRange,
    PayrollRule.invalidAmount => l10n.payrollRuleInvalidAmount,
    PayrollRule.invalidInstallments => l10n.payrollRuleInvalidInstallments,
    PayrollRule.monthLocked => l10n.payrollRuleMonthLocked,
    PayrollRule.noContract => l10n.payrollRuleNoContract,
    PayrollRule.advanceKindDisabled => l10n.payrollRuleAdvanceKindDisabled,
    PayrollRule.alreadyDeducted => l10n.payrollRuleAlreadyDeducted,
    PayrollRule.followsExpense => l10n.payrollRuleFollowsExpense,
    PayrollRule.advanceTypeMissing => l10n.payrollRuleAdvanceTypeMissing,
    PayrollRule.notValidated => l10n.payrollRuleNotValidated,
    PayrollRule.nothingToDisburse => l10n.payrollRuleNothingToDisburse,
    PayrollRule.alreadyDisbursed => l10n.payrollRuleAlreadyDisbursed,
    PayrollRule.exceedsBalance => l10n.payrollRuleExceedsBalance,
    PayrollRule.signatureRequired => l10n.payrollRuleSignatureRequired,
    PayrollRule.mobileDetailsRequired => l10n.payrollRuleMobileDetails,
    PayrollRule.invalidReference => l10n.payrollRuleInvalidReference,
    PayrollRule.bankDetailsRequired => l10n.payrollRuleBankDetails,
    PayrollRule.laterPayrollLocked => l10n.payrollRuleLaterLocked,
    PayrollRule.monthOutOfRange => l10n.payrollRuleMonthOutOfRange,
    PayrollRule.invalidData => l10n.payrollRuleInvalidData,
    PayrollRule.alreadyCancelled => l10n.payrollRuleAlreadyCancelled,
    PayrollRule.forbidden => l10n.payrollRuleForbidden,
    PayrollRule.parentRefused => l10n.payrollRuleParentRefused,
    PayrollRule.stale => l10n.payrollStaleBanner,
    PayrollRule.deductionTypeInUse => l10n.payrollRuleDeductionTypeInUse,
    PayrollRule.deductionTypeLabelTaken =>
      l10n.payrollRuleDeductionTypeLabelTaken,
    PayrollRule.deductionTypeLimitReached => l10n.payrollRuleDeductionTypeLimit,
    PayrollRule.deductionTypeRefused => l10n.payrollRuleDeductionTypeRefused,
    PayrollRule.deductionTypeCodeTaken =>
      l10n.payrollRuleDeductionTypeCodeTaken,
    PayrollRule.deductionTypeFieldLocked =>
      l10n.payrollRuleDeductionTypeFieldLocked,
    PayrollRule.deductionTypeCurrencyUnknown =>
      l10n.payrollRuleDeductionTypeCurrencyUnknown,
    PayrollRule.deductionTypeArchived => l10n.payrollRuleDeductionTypeArchived,
    PayrollRule.deductionCurrencyMismatch => l10n.payrollRuleDeductionCurrency,
    PayrollRule.deductionTypeGone => l10n.payrollRuleDeductionTypeGone,
    PayrollRule.deductionTypeUnknown => l10n.payrollRuleDeductionTypeUnknown,
  };

  /// Un refus du serveur en mots : la règle qu'il dit quand on la connaît,
  /// sinon son code tel quel.
  static String serverRefusal(
    AppLocalizations l10n,
    String? code, {
    String? month,
  }) {
    final rule = payrollRuleOfServerCode(code);
    return rule == null
        ? l10n.payrollRefusedOther(code ?? '—')
        : PayrollLabels.rule(l10n, rule, month: month);
  }

  /// Pourquoi un versement attend d'être régularisé.
  static String refusal(AppLocalizations l10n, String? code) => switch (code) {
    'PAYROLL_REOPENED_SINCE' => l10n.payrollRefusedReopened,
    'ALREADY_DISBURSED' => l10n.payrollRefusedDouble,
    'DISBURSEMENT_EXCEEDS_BALANCE' => l10n.payrollRefusedExceeds,
    _ => serverRefusal(l10n, code),
  };
}
