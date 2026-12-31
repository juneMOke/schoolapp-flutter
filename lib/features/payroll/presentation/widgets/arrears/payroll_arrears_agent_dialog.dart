import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'on fait depuis le détail d'un agent. Rien ne s'y verse : « Verser »
/// ouvre l'assistant des paiements, qui a son circuit.
enum PayrollArrearsChoice { pay, prioritize, unprioritize, record }

/// Les arriérés d'un agent, un mois par ligne : depuis quand, pourquoi, et ce
/// qui reste.
class PayrollArrearsAgentDialog extends StatelessWidget {
  final String name;
  final PayrollDebtor debtor;
  final String currentMonth;

  /// Verser et prioriser : `hr.pay.write`.
  final bool canWrite;

  /// Faux depuis le dossier lui-même.
  final bool showRecord;

  const PayrollArrearsAgentDialog({
    super.key,
    required this.name,
    required this.debtor,
    required this.currentMonth,
    required this.canWrite,
    this.showRecord = true,
  });

  static Future<PayrollArrearsChoice?> show(
    BuildContext context,
    PayrollArrearsAgentDialog dialog,
  ) => showKubaPopin<PayrollArrearsChoice>(context, dialog);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void choose(PayrollArrearsChoice choice) =>
        Navigator.of(context).pop(choice);
    final due = [
      for (final currency in debtor.currencies)
        PayrollLabels.money(debtor.dueIn(currency), currency),
    ].join(' + ');
    return KubaPopin(
      width: AppDimensions.payrollDialogWidth,
      overtitle: l10n.payrollArrearsTitle,
      title: l10n.payrollArrearsAgentTitle(name, due),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _Months(debtor: debtor, currentMonth: currentMonth),
          Text(
            debtor.isReserved
                ? l10n.payrollDebtReservedHint
                : l10n.payrollDebtPayHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (debtor.salaries.isEmpty && canWrite)
            PayrollTone.current.notice(l10n.payrollDebtManualNoPriority),
        ],
      ),
      actions: [
        if (canWrite && debtor.salaries.isNotEmpty)
          KubaButton(
            tone: KubaButtonTone.caution,
            label: debtor.prioritized
                ? l10n.payrollArrearsUnprioritize
                : l10n.payrollArrearsPrioritize,
            icon: Icons.flag_outlined,
            onPressed: () => choose(
              debtor.prioritized
                  ? PayrollArrearsChoice.unprioritize
                  : PayrollArrearsChoice.prioritize,
            ),
          ),
        if (showRecord)
          KubaButton(
            tone: KubaButtonTone.outline,
            label: l10n.payrollDebtRecord,
            icon: Icons.folder_shared_outlined,
            onPressed: () => choose(PayrollArrearsChoice.record),
          ),
        KubaButton(
          tone: KubaButtonTone.outline,
          label: l10n.payrollClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (canWrite && !debtor.isReserved)
          KubaButton(
            label: l10n.payrollDebtPay,
            icon: Icons.payments_outlined,
            onPressed: () => choose(PayrollArrearsChoice.pay),
          ),
      ],
    );
  }
}

class _Months extends StatelessWidget {
  final PayrollDebtor debtor;
  final String currentMonth;

  const _Months({required this.debtor, required this.currentMonth});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, debt) in debtor.debts.indexed) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: LayoutBuilder(
              builder: (context, box) => _row(
                context,
                debt,
                box.maxWidth >= AppBreakpoints.payrollPayslipBalanceRowMin,
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _row(BuildContext context, PayrollDebt debt, bool wide) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final month = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          PayrollDebtLabels.monthTitle(context, debt.month),
          style: AppTypography.titleSmall,
        ),
        Text(
          l10n.payrollArrearsAge(
            PayrollMonth.between(debt.month, currentMonth),
          ),
          style: muted,
        ),
      ],
    );
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            PayrollDebtLabels.origin(l10n, debt).pill(),
            if (debt.prioritized)
              PayrollTag(
                l10n.payrollArrearsPriority,
                Icons.flag_outlined,
                AppColors.terreCuite,
                AppColors.terreCuiteSoft,
              ).pill(),
          ],
        ),
        Text(calculation(l10n, debt), style: muted),
      ],
    );
    final amount = Text(
      PayrollLabels.money(debt.dueInCents, debt.currency),
      style: AppTypography.titleMedium.copyWith(
        color: PayrollDebtLabels.origin(l10n, debt).ink,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    if (wide) {
      return Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(flex: 3, child: month),
          Expanded(flex: 6, child: detail),
          amount,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: month),
            amount,
          ],
        ),
        detail,
      ],
    );
  }

  /// « Net 397,30 $ · versé 238,38 $ · Versé à 60 % · motif ».
  static String calculation(AppLocalizations l10n, PayrollDebt debt) {
    String money(int cents) => PayrollLabels.money(cents, debt.currency);
    final payout = debt.salary?.line.payout;
    final share = debt.paidSharePercent;
    final why = share != null
        ? l10n.payrollArrearsRate(share)
        : payout == null || !payout.isReduced
        ? null
        : payout.fixed
        ? l10n.payrollArrearsFixed(money(payout.toPayInCents))
        : l10n.payrollArrearsRate(payout.ratePercent ?? 100);
    final reason = debt.reason?.trim() ?? '';
    return [
      debt.manual == null
          ? l10n.payrollArrearsNetPaid(
              money(debt.netInCents),
              money(debt.paidInCents),
            )
          : l10n.payrollDebtManualPaid(
              money(debt.netInCents),
              money(debt.paidInCents),
            ),
      ?why,
      if (reason.isNotEmpty) reason,
    ].join(' · ');
  }
}
