import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/ledger/payroll_ledger_actions.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_accounts.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_agent_month_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_calc_view.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_status_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_content.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_sheet.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_figures.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_payments.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois lectures d'une fiche de paie ; [wire] est la valeur de l'adresse.
enum PayrollRecordTab {
  calculation(null),
  payslip('bulletin'),
  payments('versements');

  const PayrollRecordTab(this.wire);
  final String? wire;

  static PayrollRecordTab fromWire(String? value) =>
      values.firstWhere((tab) => tab.wire == value, orElse: () => calculation);
}

/// La fiche de paie du mois choisi : état et gestes, brut − retenues = net,
/// puis le calcul, le bulletin ou les versements.
class PayrollRecordSheet extends StatelessWidget {
  final PayrollSnapshot snapshot;
  final PayrollPaymentLedger ledger;
  final PayrollAgentMonth month;
  final PayrollRecordTab tab;
  final bool canWrite;
  final ValueChanged<PayrollRecordTab> onTab;

  const PayrollRecordSheet({
    super.key,
    required this.snapshot,
    required this.ledger,
    required this.month,
    required this.tab,
    required this.canWrite,
    required this.onTab,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final content = PayrollPayslipContent.of(
      context,
      snapshot: snapshot,
      view: month.view,
      line: month.line,
      listIdleRubrics: tab == PayrollRecordTab.calculation,
    );
    final scale = _scale(l10n);
    void openPayment(PayrollDisbursement disbursement) => unawaited(
      PayrollLedgerActions(
        context,
      ).openDisbursement(month.line, disbursement, canWrite: canWrite),
    );
    return DecoratedBox(
      decoration: PayrollSectionCard.decoration,
      child: LayoutBuilder(
        builder: (context, box) => Padding(
          padding: EdgeInsets.all(
            box.maxWidth < AppBreakpoints.dataTableCardsMax
                ? AppSpacing.md
                : AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.md,
                children: [
                  _heading(context, l10n),
                  PayrollAgentMonthActions(
                    month: month,
                    snapshot: snapshot,
                    onPayments: tab == PayrollRecordTab.payments
                        ? null
                        : () => onTab(PayrollRecordTab.payments),
                  ),
                ],
              ),
              _equation(l10n),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _tabs(l10n),
              ),
              switch (tab) {
                PayrollRecordTab.calculation => PayrollCalcView(
                  content: content,
                  month: month,
                  payout: PayrollRecordPayout(
                    ledger: ledger,
                    month: month,
                    onOpen: openPayment,
                  ),
                ),
                PayrollRecordTab.payslip => Center(
                  child: PayrollPayslipSheet(content: content),
                ),
                PayrollRecordTab.payments => PayrollRecordPayments(
                  ledger: ledger,
                  month: month,
                  onOpen: openPayment,
                ),
              },
              if (scale != null)
                Text(
                  scale,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.payrollAgentPanelEyebrow.toUpperCase(),
        style: AppTypography.eyebrow.copyWith(color: AppColors.textMutedAa),
      ),
      Text(
        PayrollDebtLabels.monthTitle(context, month.month),
        style: AppTypography.serifTitle.copyWith(
          color: AppColors.bleuProfond,
          fontSize: AppTypography.headlineMedium.fontSize,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          PayrollStatusPill(phase: month.phase),
          if (month.isFrozen && !month.isLegacy)
            PayrollSettlementPill(
              status: PayrollAccounts.standingOf(ledger, month.line),
            ),
        ],
      ),
    ],
  );

  Widget _equation(AppLocalizations l10n) {
    final line = month.line;
    String money(int cents) => PayrollLabels.money(cents, line.currency);
    final withheld = line.grossInCents - line.netInCents;
    final left = month.isFrozen ? ledger.leftOf(line) : line.netInCents;
    final owes = month.isFrozen && left > 0;
    return PayrollRecordFigures(
      signs: const ['−', '=', '·'],
      figures: [
        PayrollRecordFigure(
          label: l10n.payrollRecordGross,
          amounts: [money(line.grossInCents)],
          ink: AppColors.textPrimary,
          soft: AppColors.surfaceAlt,
        ),
        PayrollRecordFigure(
          label: l10n.payrollCalcDeductions,
          amounts: [withheld > 0 ? '− ${money(withheld)}' : money(0)],
          ink: withheld > 0 ? AppColors.error : AppColors.textSecondary,
          soft: AppColors.gestureDangerSoft,
        ),
        PayrollRecordFigure(
          label: l10n.payrollRecordNetMonth,
          amounts: [money(line.netInCents)],
          ink: AppColors.bleuProfond,
          soft: AppColors.gestureInfoSoft,
        ),
        PayrollRecordFigure(
          label: month.isFrozen
              ? l10n.payrollRecordToReceive
              : l10n.payrollDebtToPay,
          amounts: [money(left)],
          ink: owes ? AppColors.error : AppColors.gestureOk,
          soft: owes ? AppColors.gestureDangerSoft : AppColors.gestureOkSoft,
        ),
      ],
    );
  }

  Widget _tabs(AppLocalizations l10n) => SegmentedTabFilter<PayrollRecordTab>(
    style: SegmentedTabFilterStyle.light,
    options: [
      SegmentedTabOption(
        label: l10n.payrollRecordTabCalc,
        value: PayrollRecordTab.calculation,
        icon: Icons.list_rounded,
      ),
      SegmentedTabOption(
        label: l10n.payrollAgentSegmentPayslip,
        value: PayrollRecordTab.payslip,
        icon: Icons.description_outlined,
      ),
      SegmentedTabOption(
        label: l10n.payrollAgentPayments,
        value: PayrollRecordTab.payments,
        icon: Icons.payments_outlined,
      ),
    ],
    selected: tab,
    onSelected: onTab,
  );

  /// « Barème figé à la validation : 21 j de référence · absences retenues. »
  /// Rien pour un vacataire à l'heure.
  String? _scale(AppLocalizations l10n) {
    final line = month.line;
    final d = line.deductions;
    final days = d.workDaysDivisor;
    if (days == null) return null;
    // Une ligne figée dit elle-même si l'absence a été retenue : le réglage de
    // l'école a pu changer depuis.
    final deducted = line.frozen && (d.absentDays ?? 0) > 0
        ? d.absenceInCents > 0
        : month.view.absenceDeductionEnabled;
    final absences = deducted
        ? l10n.payrollAgentAbsencesDeducted
        : l10n.payrollAgentAbsencesIndicative;
    return line.frozen
        ? l10n.payrollAgentScaleFrozen(days, absences)
        : l10n.payrollAgentScaleCurrent(days, absences);
  }
}
