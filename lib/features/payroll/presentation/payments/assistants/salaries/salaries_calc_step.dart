import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 2 : d'où vient le net de chacun. Tant que le mois n'est pas
/// verrouillé, le crayon corrige les éléments variables.
class SalariesCalcStep extends StatelessWidget {
  final PayrollSalariesPlan plan;
  final PayrollSnapshot snapshot;

  /// `null` : le calcul est verrouillé, ou le compte ne l'écrit pas.
  final ValueChanged<PayrollSalaryRow>? onEdit;
  final ValueChanged<PayrollSalaryRow> onDetail;
  final bool locked;

  const SalariesCalcStep({
    super.key,
    required this.plan,
    required this.snapshot,
    required this.onEdit,
    required this.onDetail,
    required this.locked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = plan.selected.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        EteeloNotice.tinted(
          icon: Icons.info_outline,
          ink: AppColors.bleuArdoise,
          background: AppColors.finFeesIconBlueSoft,
          message: [
            l10n.payrollWizardCalcIntro(
              PayrollPaymentLabels.month(context, plan.choices.month),
            ),
            if (locked)
              l10n.payrollWizardCalcLocked
            else if (onEdit != null)
              l10n.payrollWizardCalcEdit,
          ].join(' '),
        ),
        DashPager(
          total: rows.length,
          question: plan.choices.month,
          builder: (from, to) => LayoutBuilder(
            builder: (context, box) =>
                box.maxWidth < AppBreakpoints.dataTableCardsMax
                ? _cards(context, l10n, rows.sublist(from, to))
                : _table(context, l10n, rows.sublist(from, to)),
          ),
        ),
      ],
    );
  }

  String _money(int cents) => cents == 0
      ? PayrollPaymentLabels.none
      : PayrollPaymentLabels.money(cents, plan.choices.currency);

  String _minus(int cents) =>
      cents == 0 ? PayrollPaymentLabels.none : '− ${_money(cents)}';

  Widget _name(PayrollSalaryRow row) => PaymentAgentName(
    member: snapshot.member(row.staffMemberId),
    staffMemberId: row.staffMemberId,
  );

  List<Widget> _buttons(AppLocalizations l10n, PayrollSalaryRow row) {
    final name =
        snapshot.member(row.staffMemberId)?.fullName ?? row.staffMemberId;
    return [
      if (onEdit case final edit?)
        IconButton(
          constraints: const BoxConstraints.tightFor(
            width: AppDimensions.minTouchTarget,
            height: AppDimensions.minTouchTarget,
          ),
          tooltip: l10n.payrollWizardVariables(name),
          onPressed: () => edit(row),
          icon: const Icon(Icons.edit_outlined, color: AppColors.bleuArdoise),
        ),
      EteeloRowEyeButton(
        tooltip: l10n.payrollWizardDetail(name),
        onPressed: () => onDetail(row),
      ),
    ];
  }

  Widget _table(
    BuildContext context,
    AppLocalizations l10n,
    List<PayrollSalaryRow> rows,
  ) {
    const figure = AppDimensions.payWizardShare + AppSpacing.md;
    const widths = <double?>[
      null,
      figure,
      figure,
      figure,
      figure,
      figure,
      figure,
      AppDimensions.minTouchTarget * 2,
    ];
    Widget figureOf(String text, {Color? color, bool strong = false}) => Text(
      text,
      textAlign: TextAlign.end,
      style: EteeloColumnTableRow.figures(color: color, strong: strong),
    );
    return EteeloColumnTable(
      minWidth: AppBreakpoints.sideBySideMin,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: const {1, 2, 3, 4, 5, 6},
      headers: [
        l10n.payrollPaymentsColAgent,
        l10n.payrollWizardColGross,
        l10n.payrollWizardColAbsences,
        l10n.payrollWizardColDeductions,
        l10n.payrollWizardColLoans,
        l10n.payrollWizardColAlready,
        l10n.payrollWizardTileNet,
        '',
      ],
      rowCount: rows.length,
      row: (context, index) {
        final row = rows[index];
        final line = row.line;
        return EteeloColumnTableRow(
          key: ValueKey(row.staffMemberId),
          widths: widths,
          cells: [
            _name(row),
            figureOf(_money(line.grossInCents)),
            figureOf(
              _minus(line.deductions.absenceInCents),
              color: AppColors.error,
            ),
            figureOf(
              _minus(
                line.deductions.totalInCents - line.deductions.absenceInCents,
              ),
              color: AppColors.error,
            ),
            figureOf(_minus(line.advanceInCents), color: AppColors.gestureWarn),
            figureOf(_money(row.engagedInCents)),
            figureOf(
              _money(row.dueInCents),
              color: AppColors.financeInk,
              strong: true,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: _buttons(l10n, row),
            ),
          ],
        );
      },
    );
  }

  Widget _cards(
    BuildContext context,
    AppLocalizations l10n,
    List<PayrollSalaryRow> rows,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      for (final row in rows)
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Row(
                children: [
                  Expanded(child: _name(row)),
                  Text(
                    _money(row.dueInCents),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        '${l10n.payrollWizardColGross} '
                            '${_money(row.line.grossInCents)}',
                        if (row.line.deductions.totalInCents > 0)
                          '${l10n.payrollWizardColDeductions} '
                              '${_minus(row.line.deductions.totalInCents)}',
                        if (row.line.advanceInCents > 0)
                          '${l10n.payrollWizardColLoans} '
                              '${_minus(row.line.advanceInCents)}',
                        if (row.engagedInCents > 0)
                          l10n.payrollWizardAlready(_money(row.engagedInCents)),
                      ].join(' · '),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  ..._buttons(l10n, row),
                ],
              ),
            ],
          ),
        ),
    ],
  );
}
