import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un geste fait, et ce qu'il demande : un motif libre pour refuser, un
/// motif de la liste pour signaler.
class PayrollManualArrearGestureForm extends StatelessWidget {
  final PayrollPaymentGestureKind kind;
  final ManualArrear arrear;
  final TextEditingController reason;
  final List<PayrollChoice> flagReasons;
  final String? flagCode;
  final ValueChanged<String> onFlagCode;
  final VoidCallback onChanged;

  const PayrollManualArrearGestureForm({
    super.key,
    required this.kind,
    required this.arrear,
    required this.reason,
    required this.flagReasons,
    required this.flagCode,
    required this.onFlagCode,
    required this.onChanged,
  });

  /// Le bouton qui ouvre le geste.
  static String ask(
    AppLocalizations l10n,
    PayrollPaymentGestureKind kind, {
    bool again = false,
  }) => switch (kind) {
    PayrollPaymentGestureKind.approve => l10n.payrollManualApprove,
    PayrollPaymentGestureKind.reject => l10n.payrollManualReject,
    PayrollPaymentGestureKind.withdraw => l10n.payrollManualWithdraw,
    PayrollPaymentGestureKind.reviewConform => l10n.payrollManualConform,
    PayrollPaymentGestureKind.reviewFlag =>
      again ? l10n.payrollManualFlagAgain : l10n.payrollManualFlag,
    _ => l10n.payrollManualCancelDeclaration,
  };

  /// Le bouton qui le confirme.
  static String confirm(
    AppLocalizations l10n,
    PayrollPaymentGestureKind kind,
  ) => switch (kind) {
    PayrollPaymentGestureKind.approve => l10n.payrollManualApproveConfirm,
    PayrollPaymentGestureKind.reject => l10n.payrollManualRejectConfirm,
    PayrollPaymentGestureKind.withdraw => l10n.payrollManualWithdrawConfirm,
    PayrollPaymentGestureKind.reviewConform => l10n.payrollManualConformConfirm,
    PayrollPaymentGestureKind.reviewFlag => l10n.payrollManualFlagConfirm,
    _ => l10n.payrollManualCancelDeclarationConfirm,
  };

  String _explain(AppLocalizations l10n) {
    final total = PayrollLabels.money(arrear.totalInCents, arrear.currency);
    final agents = arrear.staffMemberIds.length;
    return switch (kind) {
      PayrollPaymentGestureKind.approve => l10n.payrollManualApproveHint(
        total,
        agents,
      ),
      PayrollPaymentGestureKind.reject => l10n.payrollManualRejectHint,
      PayrollPaymentGestureKind.withdraw => l10n.payrollManualWithdrawHint,
      PayrollPaymentGestureKind.reviewConform => l10n.payrollManualConformHint,
      PayrollPaymentGestureKind.reviewFlag => l10n.payrollManualFlagHint,
      _ => l10n.payrollManualCancelDeclarationHint(total),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(_explain(l10n), style: AppTypography.bodyMedium),
        if (kind.needsFlagReason) ...[
          Text(
            l10n.payrollManualFlagPick,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final choice in flagReasons)
                EteeloFilterChip(
                  label: choice.label,
                  selected: choice.code == flagCode,
                  color: AppColors.gestureWarn,
                  soft: AppColors.gestureWarnSoft,
                  ink: AppColors.gestureWarn,
                  onTap: () => onFlagCode(choice.code),
                ),
            ],
          ),
        ],
        if (kind.needsReason || kind.needsFlagReason)
          EteeloTextInput(
            controller: reason,
            label: kind.needsReason
                ? l10n.payrollManualReason
                : l10n.payrollManualFlagNote,
            placeholder: kind.needsReason ? l10n.payrollManualReasonHint : null,
            required: kind.needsReason,
            maxLines: 3,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                PayrollPaymentGestureKind.maxReasonLength,
              ),
            ],
            onChanged: (_) => onChanged(),
          ),
      ],
    );
  }
}
