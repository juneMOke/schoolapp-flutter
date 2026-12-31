import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_amount_row.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_tranche_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le net, ce qui en est perçu et ce qui reste, sur fond sombre.
class PayrollRecordBalance extends StatelessWidget {
  final PayrollPaymentLedger ledger;
  final PayrollAgentMonth month;

  const PayrollRecordBalance({
    super.key,
    required this.ledger,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = month.line;
    final net = line.netInCents;
    final left = ledger.leftOf(line);
    final paid = month.isLegacy ? net : ledger.paidOf(line);
    final part = net <= 0 ? 1.0 : (paid / net).clamp(0.0, 1.0);
    String money(int cents) => PayrollLabels.money(cents, line.currency);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    Widget figure(String label, int cents, Color color, String? detail) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: muted),
            Text(
              money(cents),
              style: AppTypography.titleLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (detail != null) Text(detail, style: muted),
          ],
        );
    final figures = [
      figure(l10n.payrollCalcNetToPay, net, AppColors.kubaBannerOn, null),
      figure(
        l10n.payrollRecordAlreadyReceived,
        paid,
        AppColors.finDashTileCdf,
        l10n.payrollRecordPaymentsCount(month.settlement.disbursements.length),
      ),
      figure(
        l10n.payrollRecordToReceive,
        left,
        left > 0 ? AppColors.orDoux : AppColors.kubaBannerOn,
        left > 0 ? l10n.payrollRecordSchoolDebt : null,
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.bleuProfond,
        borderRadius: AppRadius.brLg,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            if (box.maxWidth >= AppBreakpoints.payrollPayslipBalanceRowMin)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [for (final f in figures) Expanded(child: f)],
              )
            else
              ...figures,
            PayrollGauge(
              value: part,
              color: AppColors.vertSavane,
              track: AppColors.kubaBannerTile,
            ),
            Text(
              l10n.payrollRecordSettledPart((part * 100).floor()),
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// L'onglet « Versements » : le solde, puis chaque versement reçu.
class PayrollRecordPayments extends StatelessWidget {
  final PayrollPaymentLedger ledger;
  final PayrollAgentMonth month;
  final ValueChanged<PayrollDisbursement> onOpen;

  const PayrollRecordPayments({
    super.key,
    required this.ledger,
    required this.month,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!month.isFrozen) {
      return PayrollTone.draft.notice(
        l10n.payrollCalcAfterValidation,
        icon: Icons.lock_clock_outlined,
      );
    }
    final received = month.settlement.disbursements;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        PayrollRecordBalance(ledger: ledger, month: month),
        if (month.isLegacy)
          Text(l10n.payrollRecordLegacy, style: AppTypography.bodySmall)
        else if (received.isEmpty)
          Text(l10n.payrollRecordNoPayment, style: AppTypography.bodySmall)
        else
          PayrollTrancheList(
            disbursements: received,
            onOpen: onOpen,
          ),
      ],
    );
  }
}

/// La quatrième partie du calcul : ce que les paiements ont décidé de verser,
/// ce qui en reste différé. Un mois d'avant les paiements garde le taux figé
/// sur sa ligne.
class PayrollRecordPayout extends StatelessWidget {
  final PayrollPaymentLedger ledger;
  final PayrollAgentMonth month;

  /// Ouvre un versement reçu.
  final ValueChanged<PayrollDisbursement> onOpen;

  const PayrollRecordPayout({
    super.key,
    required this.ledger,
    required this.month,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = month.line;
    String money(int cents) => PayrollLabels.money(cents, line.currency);
    if (!month.isFrozen) {
      return PayrollTone.draft.notice(
        l10n.payrollCalcAfterValidation,
        icon: Icons.lock_clock_outlined,
      );
    }
    final payments = ledger.salaryPaymentsOf(line);
    final payout = line.payout;
    final percent = payout?.ratePercent;
    final deferred = ledger.progressOf(line).deferredInCents;
    final reason = payout?.reason?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        for (final (payment, cents) in payments)
          PayrollAmountRow(
            l10n.payrollRecordPaymentLine(
              payment.reference ?? l10n.payrollManualNumberPending,
              payment.sharePercent,
            ),
            money(cents),
          ),
        if (payments.isEmpty)
          PayrollAmountRow(
            payout?.fixed ?? false
                ? l10n.payrollCalcFixed
                : percent == null || percent >= 100
                ? l10n.payrollCalcRateFull
                : l10n.payrollCalcRate(percent),
            money(line.toPayInCents),
          ),
        if (payments.isEmpty && reason.isNotEmpty)
          Text(
            reason,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        if (deferred > 0)
          PayrollAmountRow(
            l10n.payrollCalcDeferred,
            money(deferred),
            ink: PayrollTone.submitted.ink,
          ),
        const SizedBox(height: AppSpacing.xs),
        PayrollRecordBalance(ledger: ledger, month: month),
        if (month.settlement.disbursements.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          PayrollTrancheList(
            disbursements: month.settlement.disbursements,
            onOpen: onOpen,
          ),
        ],
      ],
    );
  }
}
