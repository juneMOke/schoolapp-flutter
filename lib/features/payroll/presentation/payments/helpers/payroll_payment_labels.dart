import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_outcome.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés des paiements, en un seul endroit.
abstract final class PayrollPaymentLabels {
  static const String none = '—';

  static String money(int cents, String currency) =>
      MoneyFormat.format(Money(cents, currency));

  /// « 2 759,00 $ · 150 000 FC » ; [empty] quand il n'y a rien.
  static String amounts(Map<String, int> amounts, {String empty = none}) {
    final shown = [
      for (final MapEntry(:key, :value) in amounts.entries)
        if (value != 0) money(value, key),
    ];
    return shown.isEmpty ? empty : shown.join(' · ');
  }

  /// « août 2026 ».
  static String month(BuildContext context, String month) =>
      PayrollLabels.month(context, month);

  static String monthTitle(BuildContext context, String month) {
    final text = PayrollLabels.month(context, month);
    return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// « 5 sept. 2026 » : la liste remonte à plusieurs années.
  static String day(BuildContext context, String iso) {
    final date = DateTime.tryParse(iso)?.toLocal();
    return date == null
        ? iso
        : MaterialLocalizations.of(context).formatShortDate(date);
  }

  /// « 5 sept. 2026 · 22:12 », à l'heure du poste.
  static String moment(BuildContext context, String iso) {
    final at = DateTime.tryParse(iso)?.toLocal();
    if (at == null) return iso;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${day(context, iso)} · ${two(at.hour)}:${two(at.minute)}';
  }

  /// « Salaires · Août 2026 · 2e tranche », « Arriérés ».
  static String title(BuildContext context, PayrollPaymentEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    final month = entry.month;
    if (entry.kind == PayrollPaymentKind.arrears || month == null) {
      return l10n.payrollPaymentsKindArrears;
    }
    final rank = entry.trancheRank ?? 1;
    return [
      l10n.payrollPaymentsRowSalaries(monthTitle(context, month)),
      if (rank > 1) l10n.payrollPaymentsTranche(rank),
    ].join(' · ');
  }

  static String reference(AppLocalizations l10n, PayrollPaymentEntry entry) =>
      entry.isHistory
      ? l10n.payrollPaymentsNoNumber
      : entry.payment!.reference ?? l10n.payrollPaymentsNumberPending;

  static String status(
    AppLocalizations l10n,
    PayrollPaymentStatus status, {
    bool long = false,
  }) => switch (status) {
    PayrollPaymentStatus.draft => l10n.payrollPaymentsStateDraft,
    PayrollPaymentStatus.submitted => l10n.payrollPaymentsStateSubmitted,
    PayrollPaymentStatus.approved =>
      long
          ? l10n.payrollPaymentsStateApprovedLong
          : l10n.payrollPaymentsStateApproved,
    PayrollPaymentStatus.paid => l10n.payrollPaymentsStatePaid,
    PayrollPaymentStatus.closed => l10n.payrollPaymentsStateClosed,
    PayrollPaymentStatus.rejected => l10n.payrollPaymentsStateRejected,
    PayrollPaymentStatus.cancelled => l10n.payrollPaymentsStateCancelled,
    PayrollPaymentStatus.unknown => l10n.payrollPaymentsStateUnknown,
  };

  static String review(AppLocalizations l10n, PayrollReviewStatus review) =>
      switch (review) {
        PayrollReviewStatus.toReview => l10n.payrollPaymentsStateToReview,
        PayrollReviewStatus.conform => l10n.payrollPaymentsStateConform,
        PayrollReviewStatus.flagged => l10n.payrollPaymentsStateFlagged,
        PayrollReviewStatus.unknown => l10n.payrollPaymentsStateUnknown,
      };

  /// L'origine d'un élément : le mois de paie, ou celui d'un arriéré créé à la
  /// main.
  static String item(
    BuildContext context,
    PayrollPaymentItem item,
    PayrollPaymentBook book,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (item.source == PayrollItemSource.payroll) {
      return monthTitle(context, item.key);
    }
    final arrear = book.manualArrear(item.key);
    return l10n.payrollPaymentsManualItem(
      arrear == null ? none : month(context, arrear.originMonth),
    );
  }

  /// Ce que dit le geste accepté.
  static String done(AppLocalizations l10n, PayrollPaymentGestureKind kind) =>
      switch (kind) {
        PayrollPaymentGestureKind.submit => l10n.payrollPaymentsDoneSubmitted,
        PayrollPaymentGestureKind.withdraw => l10n.payrollPaymentsDoneWithdrawn,
        PayrollPaymentGestureKind.approve => l10n.payrollPaymentsDoneApproved,
        PayrollPaymentGestureKind.reject => l10n.payrollPaymentsDoneRejected,
        PayrollPaymentGestureKind.correct => l10n.payrollPaymentsDoneCorrected,
        PayrollPaymentGestureKind.delete => l10n.payrollPaymentsDoneDeleted,
        PayrollPaymentGestureKind.close => l10n.payrollPaymentsDoneClosed,
        PayrollPaymentGestureKind.reviewConform =>
          l10n.payrollPaymentsDoneConform,
        PayrollPaymentGestureKind.reviewFlag => l10n.payrollPaymentsDoneFlagged,
        PayrollPaymentGestureKind.cancelDeclaration =>
          l10n.payrollPaymentsDoneCancelled,
        PayrollPaymentGestureKind.declare ||
        PayrollPaymentGestureKind.unknown => l10n.payrollPaymentsStatePaid,
      };

  static String? gate(AppLocalizations l10n, PayrollActionGate gate) =>
      switch (gate) {
        PayrollActionGate.offline => l10n.payrollPaymentsNeedsNetwork,
        PayrollActionGate.busy => l10n.payrollPaymentsBusy,
        _ => null,
      };

  static String rule(
    AppLocalizations l10n,
    PayrollPaymentRule rule,
  ) => switch (rule) {
    PayrollPaymentRule.notApplicable => l10n.payrollPaymentsRuleNotApplicable,
    PayrollPaymentRule.forbidden => l10n.payrollPaymentsRuleForbidden,
    PayrollPaymentRule.busy => l10n.payrollPaymentsRuleBusy,
    PayrollPaymentRule.offline => l10n.payrollPaymentsRuleOffline,
    PayrollPaymentRule.empty => l10n.payrollPaymentsRuleEmpty,
    PayrollPaymentRule.invalid => l10n.payrollPaymentsRuleInvalid,
    PayrollPaymentRule.stale => l10n.payrollPaymentsRuleStale,
    PayrollPaymentRule.exceedsAvailable => l10n.payrollPaymentsRuleExceeds,
    PayrollPaymentRule.attendanceOpen => l10n.payrollPaymentsRuleAttendance,
    PayrollPaymentRule.previousNotValidated => l10n.payrollPaymentsRulePrevious,
    PayrollPaymentRule.laterPayrollLocked => l10n.payrollPaymentsRuleLater,
    PayrollPaymentRule.reasonRequired => l10n.payrollPaymentsRuleReason,
    PayrollPaymentRule.flagReasonRequired => l10n.payrollPaymentsRuleFlagReason,
    PayrollPaymentRule.declarationDisabled =>
      l10n.payrollPaymentsRuleDeclarationOff,
    PayrollPaymentRule.declarationLimitExceeded =>
      l10n.payrollPaymentsRuleDeclarationLimit,
    PayrollPaymentRule.proofRequired => l10n.payrollPaymentsRuleProofRequired,
    PayrollPaymentRule.tooManyProofs => l10n.payrollPaymentsRuleTooManyProofs,
    PayrollPaymentRule.proofUnsupported =>
      l10n.payrollPaymentsRuleProofUnsupported,
    PayrollPaymentRule.proofTooLarge => l10n.payrollPaymentsRuleProofTooLarge,
    PayrollPaymentRule.approvalMethodUnknown =>
      l10n.payrollPaymentsRuleApprovalMethod,
    PayrollPaymentRule.notValidated => l10n.payrollPaymentsRuleNotValidated,
    PayrollPaymentRule.signatureRequired => l10n.payrollPaymentsRuleSignature,
    PayrollPaymentRule.mobileDetailsRequired => l10n.payrollPaymentsRuleMobile,
    PayrollPaymentRule.bankDetailsRequired => l10n.payrollPaymentsRuleBank,
    PayrollPaymentRule.invalidReference => l10n.payrollPaymentsRuleReference,
    PayrollPaymentRule.exceedsBalance => l10n.payrollPaymentsRuleBalance,
    PayrollPaymentRule.refusedMoney => l10n.payrollPaymentsRuleRefusedMoney,
    PayrollPaymentRule.arrearInUse => l10n.payrollPaymentsRuleArrearInUse,
    PayrollPaymentRule.settingsChanged => l10n.payrollPaymentsRuleSettings,
  };

  /// Un code de refus du serveur (contrat Paie v2, §8). Ceux qui disent la
  /// même chose qu'une règle d'ici en prennent la phrase.
  static String code(AppLocalizations l10n, String? code) => switch (code) {
    'PAYROLL_PAYMENT_NOT_YET_SYNCED' ||
    'MANUAL_ARREAR_NOT_YET_SYNCED' ||
    'PAYROLL_NOT_YET_VALIDATED' => l10n.payrollPaymentsCodeWaiting,
    'PAYMENT_STALE' || 'PAYROLL_STALE' => rule(l10n, PayrollPaymentRule.stale),
    'PAYMENT_EXCEEDS_AVAILABLE' => rule(
      l10n,
      PayrollPaymentRule.exceedsAvailable,
    ),
    'PAYMENT_EMPTY' => rule(l10n, PayrollPaymentRule.empty),
    'INVALID_PAYMENT' => rule(l10n, PayrollPaymentRule.invalid),
    'ATTENDANCE_MONTH_NOT_CLOSED' => rule(
      l10n,
      PayrollPaymentRule.attendanceOpen,
    ),
    'PREVIOUS_PAYROLL_NOT_VALIDATED' => rule(
      l10n,
      PayrollPaymentRule.previousNotValidated,
    ),
    'LATER_PAYROLL_LOCKED' => rule(l10n, PayrollPaymentRule.laterPayrollLocked),
    'DEDUCTION_CURRENCY_MISMATCH' => l10n.payrollPaymentsCodeCurrency,
    'GESTURE_NOT_APPLICABLE' => rule(l10n, PayrollPaymentRule.notApplicable),
    'REASON_REQUIRED' => rule(l10n, PayrollPaymentRule.reasonRequired),
    'PAYMENT_GESTURE_FORBIDDEN' => rule(l10n, PayrollPaymentRule.forbidden),
    'DECLARATION_DISABLED' => rule(
      l10n,
      PayrollPaymentRule.declarationDisabled,
    ),
    'DECLARATION_LIMIT_EXCEEDED' => rule(
      l10n,
      PayrollPaymentRule.declarationLimitExceeded,
    ),
    'DECLARATION_PROOF_REQUIRED' => rule(
      l10n,
      PayrollPaymentRule.proofRequired,
    ),
    'PROOF_LOCKED' => l10n.payrollPaymentsCodeProofLocked,
    'PROOF_UNSUPPORTED_TYPE' => rule(l10n, PayrollPaymentRule.proofUnsupported),
    'DOCUMENT_TOO_LARGE' => rule(l10n, PayrollPaymentRule.proofTooLarge),
    'PAYMENT_NOT_PAYABLE' => l10n.payrollPaymentsCodeNotPayable,
    'STAFF_NOT_ON_PAYMENT' => l10n.payrollPaymentsCodeNotOnPayment,
    'DISBURSEMENT_EXCEEDS_BALANCE' => rule(
      l10n,
      PayrollPaymentRule.exceedsBalance,
    ),
    'PAYROLL_REOPENED_SINCE' => l10n.payrollPaymentsCodeReopened,
    'SIGNATURE_REQUIRED' => rule(l10n, PayrollPaymentRule.signatureRequired),
    'INVALID_DISBURSEMENT' => l10n.payrollPaymentsCodeIncomplete,
    'PAYMENT_REQUIRED' => l10n.payrollPaymentsCodeCircuit,
    'PAYROLL_HAS_ACTIVE_PAYMENT' => l10n.payrollPaymentsBlockerActive,
    'MANUAL_ARREAR_IN_USE' => rule(l10n, PayrollPaymentRule.arrearInUse),
    'INVALID_MANUAL_ARREAR' => l10n.payrollPaymentsCodeArrear,
    'SETTINGS_CHANGED' => rule(l10n, PayrollPaymentRule.settingsChanged),
    'PAYROLL_PAYMENT_ID_CONFLICT' => l10n.payrollPaymentsCodeConflict,
    'PAYMENT_PARENT_REFUSED' => l10n.payrollPaymentsCodeParent,
    null || '' => l10n.payrollPaymentsStateSendFailed,
    final other => l10n.payrollPaymentsCodeUnknown(other),
  };

  /// Pourquoi un geste n'est pas passé ; `null` : il l'est.
  static String? problem(
    AppLocalizations l10n,
    PayrollPaymentOutcome outcome,
    String Function(String staffMemberId) nameOf,
  ) {
    if (outcome.isWritten) return null;
    if (outcome.kind == PayrollOutcomeKind.failed) {
      return l10n.payrollPaymentsFailed;
    }
    final names = outcome.staffMemberIds.map(nameOf).toList()..sort();
    if (names.isNotEmpty &&
        (outcome.rule == PayrollPaymentRule.exceedsAvailable ||
            outcome.code == 'PAYMENT_EXCEEDS_AVAILABLE')) {
      return l10n.payrollPaymentsRuleExceedsNames(names.join(', '));
    }
    return switch ((outcome.rule, outcome.payrollRule)) {
      (final own?, _) => rule(l10n, own),
      (_, final own?) => PayrollLabels.rule(l10n, own),
      _ => code(l10n, outcome.code),
    };
  }

  /// Trie des montants par devise pour l'affichage.
  static Map<String, int> sum(Iterable<(String, int)> amounts) =>
      PayrollPaymentsOverview.sum(amounts);
}
