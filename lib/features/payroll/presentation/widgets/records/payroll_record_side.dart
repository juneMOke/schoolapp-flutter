import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_amount_row.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_loan_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_loan_ring.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_totals.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// À côté de la fiche du mois : prêts, arriérés, cumuls de l'année. Deux par
/// rangée quand la place le permet, sinon l'un sous l'autre.
class PayrollRecordSide extends StatelessWidget {
  final PayrollAgentSituation situation;
  final PayrollState state;
  final PayrollPaymentContext payments;

  /// Ses arriérés ; `null` : aucun.
  final PayrollDebtor? debtor;
  final ValueChanged<String> onSelectMonth;

  const PayrollRecordSide({
    super.key,
    required this.situation,
    required this.state,
    required this.payments,
    required this.debtor,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      _loans(context),
      _arrears(context),
      if (situation.totals.isNotEmpty)
        PayrollRecordTotals(situation: situation, ledger: payments.ledger),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final two = box.maxWidth >= AppBreakpoints.dataTableCardsMax;
        final width = two ? (box.maxWidth - AppSpacing.md) / 2 : box.maxWidth;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  static final TextStyle _muted = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );

  Widget _loans(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Refusée ou annulée, une avance n'engage plus personne.
    final advances = situation.advances.where((a) => a.isLive).toList();
    final waiting = situation.requests.where((r) => r.isInCircuit).toList();
    return PayrollSectionCard(
      icon: Icons.volunteer_activism_outlined,
      tone: AppColors.gestureWarn,
      title: l10n.payrollRecordLoansTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (advances.isEmpty && waiting.isEmpty)
            Text(l10n.payrollAgentLoansEmpty, style: _muted),
          for (final advance in advances) _loan(context, l10n, advance),
          for (final request in waiting)
            PayrollAmountRow(
              request.status == ExpenseStatus.approved
                  ? l10n.payrollRecordLoanApproved
                  : l10n.payrollRecordLoanWaiting,
              PayrollLabels.money(
                request.amount.amountInCents,
                request.amount.currency,
              ),
            ),
        ],
      ),
    );
  }

  Widget _loan(
    BuildContext context,
    AppLocalizations l10n,
    SalaryAdvance advance,
  ) {
    final currency = advance.amount.currency;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        PayrollLoanRing(advance: advance),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PayrollLoanDialog.kind(l10n, advance),
                style: AppTypography.labelLarge,
              ),
              Text(
                '${PayrollLoanDialog.reason(l10n, advance)} · '
                '${PayrollLabels.dated(context, advance.grantedOn)}',
                style: _muted,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              PayrollLabels.money(advance.remainingInCents, currency),
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.payrollRecordLoanOf(
                PayrollLabels.money(advance.amount.amountInCents, currency),
              ),
              style: _muted,
            ),
          ],
        ),
        EteeloRowEyeButton(
          tooltip: l10n.payrollLoanSchedule,
          onPressed: () async {
            final manage = await PayrollLoanDialog.show(
              context,
              PayrollLoanDialog(
                name:
                    state.snapshot.member(advance.staffMemberId)?.fullName ??
                    advance.staffMemberId,
                advance: advance,
                history: state.history,
              ),
            );
            if (manage && context.mounted) {
              PayrollLinks.go(context, AppRoutesNames.hrPayrollAdvances);
            }
          },
        ),
      ],
    );
  }

  Widget _arrears(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final debtor = this.debtor;
    return PayrollSectionCard(
      icon: Icons.schedule_rounded,
      tone: AppColors.error,
      title: l10n.payrollAgentArrearsTitle,
      child: debtor == null
          ? Row(
              spacing: AppSpacing.sm,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.gestureOk,
                  size: AppDimensions.kubaBannerActionIcon,
                ),
                Expanded(
                  child: Text(
                    l10n.payrollRecordNoArrears,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.gestureOk,
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                for (final debt in debtor.debts) _debt(context, l10n, debt),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: KubaButton(
                    tone: KubaButtonTone.outline,
                    label: l10n.payrollAgentArrearsDetail,
                    onPressed: () => PayrollArrearsActions(
                      context,
                      payments,
                    ).open(debtor, showRecord: false),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _debt(BuildContext context, AppLocalizations l10n, PayrollDebt debt) {
    String money(int cents) => PayrollLabels.money(cents, debt.currency);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      PayrollDebtLabels.monthTitle(context, debt.month),
                      style: AppTypography.labelLarge,
                    ),
                    Text(
                      [
                        if (debt.manual case final manual?)
                          PayrollDebtLabels.nature(l10n, manual.nature).label,
                        l10n.payrollAgentArrearPaid(
                          money(debt.paidInCents),
                          money(debt.netInCents),
                        ),
                        if (debt.prioritized) l10n.payrollAgentArrearPriority,
                      ].join(' · '),
                      style: _muted,
                    ),
                  ],
                ),
              ),
              Text(
                money(debt.dueInCents),
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          PayrollGauge(
            value: debt.netInCents <= 0
                ? 0
                : debt.paidInCents / debt.netInCents,
            track: AppColors.gestureDangerSoft,
          ),
        ],
      ),
    );
    // Un arriéré créé à la main n'a pas de fiche de paie à montrer.
    return debt.manual != null
        ? row
        : InkWell(onTap: () => onSelectMonth(debt.month), child: row);
  }
}
