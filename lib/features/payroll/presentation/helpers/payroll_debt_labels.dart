import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qui se dit d'une dette et d'un arriéré créé à la main : libellé, icône
/// et couleurs, en un seul endroit.
class PayrollTag {
  final String label;
  final IconData icon;
  final Color ink;
  final Color soft;

  const PayrollTag(this.label, this.icon, this.ink, this.soft);

  Widget pill({int maxLines = 1}) => EteeloTonePill(
    icon: icon,
    label: label,
    ink: ink,
    soft: soft,
    maxLines: maxLines,
  );

  PayrollTag withLabel(String label) => PayrollTag(label, icon, ink, soft);
}

abstract final class PayrollDebtLabels {
  static PayrollTag origin(AppLocalizations l10n, PayrollDebt debt) =>
      switch (debt.origin) {
        PayrollDebtOrigin.deferred => PayrollTag(
          l10n.payrollArrearsOriginDeferred,
          Icons.percent_rounded,
          AppColors.gestureWarn,
          AppColors.gestureWarnSoft,
        ),
        PayrollDebtOrigin.partial => PayrollTag(
          l10n.payrollArrearsOriginPartial,
          Icons.schedule_rounded,
          AppColors.gestureWarn,
          AppColors.gestureWarnSoft,
        ),
        PayrollDebtOrigin.unpaid => PayrollTag(
          l10n.payrollArrearsOriginUnpaid,
          Icons.cancel_outlined,
          AppColors.error,
          AppColors.gestureDangerSoft,
        ),
        PayrollDebtOrigin.manual => nature(l10n, debt.manual!.nature),
      };

  static PayrollTag nature(AppLocalizations l10n, ManualArrearNature nature) =>
      switch (nature) {
        ManualArrearNature.openingBalance => PayrollTag(
          l10n.payrollManualOpening,
          Icons.history_rounded,
          AppColors.finDashMm,
          AppColors.finDashMmSoft,
        ),
        ManualArrearNature.regularization => PayrollTag(
          l10n.payrollManualRegularization,
          Icons.sync_rounded,
          AppColors.info,
          AppColors.gestureInfoSoft,
        ),
        _ => PayrollTag(
          l10n.payrollManualOther,
          Icons.edit_note_rounded,
          AppColors.gestureNeutral,
          AppColors.gestureNeutralSoft,
        ),
      };

  /// L'état d'un arriéré créé à la main, puis sa vérification s'il a été
  /// déclaré, puis ce que la tablette en attend encore.
  static List<PayrollTag> status(AppLocalizations l10n, ManualArrear arrear) {
    PayrollTag warn(String label, IconData icon) => PayrollTag(
      label,
      icon,
      AppColors.gestureWarn,
      AppColors.gestureWarnSoft,
    );
    PayrollTag ok(String label, IconData icon) =>
        PayrollTag(label, icon, AppColors.gestureOk, AppColors.gestureOkSoft);
    PayrollTag danger(String label, IconData icon) =>
        PayrollTag(label, icon, AppColors.error, AppColors.gestureDangerSoft);
    PayrollTag neutral(String label, IconData icon) => PayrollTag(
      label,
      icon,
      AppColors.gestureNeutral,
      AppColors.gestureNeutralSoft,
    );
    return [
      switch (arrear.status) {
        ManualArrearStatus.submitted => warn(
          l10n.payrollManualToApprove,
          Icons.send_outlined,
        ),
        ManualArrearStatus.approved => danger(
          l10n.payrollManualDue,
          Icons.schedule_rounded,
        ),
        ManualArrearStatus.settled => ok(
          l10n.payrollManualSettled,
          Icons.check_circle_outline,
        ),
        ManualArrearStatus.rejected => danger(
          l10n.payrollManualRejected,
          Icons.cancel_outlined,
        ),
        ManualArrearStatus.withdrawn => neutral(
          l10n.payrollManualWithdrawn,
          Icons.undo_rounded,
        ),
        ManualArrearStatus.cancelled => neutral(
          l10n.payrollManualCancelled,
          Icons.block_rounded,
        ),
        ManualArrearStatus.unknown => neutral(
          l10n.payrollManualUnknown,
          Icons.help_outline_rounded,
        ),
        null => danger(
          l10n.payrollManualRefusedSend,
          Icons.error_outline_rounded,
        ),
      },
      ?switch (arrear.isDeclaration ? arrear.reviewStatus : null) {
        PayrollReviewStatus.toReview => warn(
          l10n.payrollManualToReview,
          Icons.fact_check_outlined,
        ),
        PayrollReviewStatus.conform => ok(
          l10n.payrollManualReviewed,
          Icons.verified_outlined,
        ),
        PayrollReviewStatus.flagged => danger(
          l10n.payrollManualFlagged,
          Icons.flag_outlined,
        ),
        _ => null,
      },
      if (arrear.syncState == RecordSyncState.pending ||
          arrear.pendingGesture != null)
        neutral(l10n.payrollManualSending, Icons.cloud_upload_outlined),
    ];
  }

  static String gesture(
    AppLocalizations l10n,
    PayrollPaymentGestureKind kind,
  ) => switch (kind) {
    PayrollPaymentGestureKind.submit => l10n.payrollManualDidSubmit,
    PayrollPaymentGestureKind.declare => l10n.payrollManualDidDeclare,
    PayrollPaymentGestureKind.approve => l10n.payrollManualDidApprove,
    PayrollPaymentGestureKind.reject => l10n.payrollManualDidReject,
    PayrollPaymentGestureKind.withdraw => l10n.payrollManualDidWithdraw,
    PayrollPaymentGestureKind.reviewConform => l10n.payrollManualDidConform,
    PayrollPaymentGestureKind.reviewFlag => l10n.payrollManualDidFlag,
    PayrollPaymentGestureKind.cancelDeclaration =>
      l10n.payrollManualDidCancelDeclaration,
    _ => l10n.payrollManualDidOther,
  };

  static String rule(AppLocalizations l10n, PayrollPaymentRule? rule) =>
      switch (rule) {
        PayrollPaymentRule.offline => l10n.payrollManualRuleOffline,
        PayrollPaymentRule.forbidden => l10n.payrollRuleForbidden,
        PayrollPaymentRule.busy => l10n.payrollManualRuleBusy,
        PayrollPaymentRule.reasonRequired => l10n.payrollManualReasonShort,
        PayrollPaymentRule.flagReasonRequired => l10n.payrollManualFlagPick,
        PayrollPaymentRule.arrearInUse => l10n.payrollManualRuleInUse,
        null => l10n.payrollToastWriteFailed,
        _ => l10n.payrollManualRuleState,
      };

  /// Pourquoi le serveur a refusé, en mots quand son code est connu.
  static String serverRefusal(AppLocalizations l10n, String? code) =>
      switch (code) {
        'MANUAL_ARREAR_IN_USE' => l10n.payrollManualRuleInUse,
        'INVALID_MANUAL_ARREAR' => l10n.payrollManualInvalid,
        'DECLARATION_DISABLED' => l10n.payrollManualDeclarationOff,
        'DECLARATION_LIMIT_EXCEEDED' => l10n.payrollManualDeclarationLimit,
        'DECLARATION_PROOF_REQUIRED' => l10n.payrollManualProofRequired,
        'GESTURE_NOT_APPLICABLE' => l10n.payrollManualRuleState,
        'PAYMENT_GESTURE_FORBIDDEN' => l10n.payrollRuleForbidden,
        'REASON_REQUIRED' => l10n.payrollManualReasonShort,
        _ => PayrollLabels.serverRefusal(l10n, code),
      };

  /// « août 2026 » en tête de phrase : « Août 2026 ».
  static String monthTitle(BuildContext context, String month) {
    final text = PayrollLabels.month(context, month);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// « août 2026 » abrégé : « août 2026 », « sept. 2026 » — l'année toujours.
  static String monthShort(AppLocalizations l10n, String month) =>
      '${PayrollLabels.monthShort(l10n, month)} ${month.substring(0, 4)}';

  /// La devise où écrire un zéro : celle des contrats de l'école.
  static String homeCurrency(PayrollSnapshot snapshot) {
    for (final contracts in snapshot.contractsByMember.values) {
      for (final contract in contracts) {
        if (contract.amount case final amount?) return amount.currency;
      }
    }
    return CurrencyCode.usd;
  }

  /// « dollars », « francs », « dollars et francs ».
  static String currencies(AppLocalizations l10n, List<String> codes) => [
    for (final code in codes)
      switch (CurrencyCode.normalize(code)) {
        CurrencyCode.usd => l10n.payrollDebtDollars,
        CurrencyCode.cdf => l10n.payrollDebtFrancs,
        final other => other,
      },
  ].join(l10n.payrollDebtCurrencyJoin);
}
