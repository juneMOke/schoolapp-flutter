import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ce que chaque salarié perçoit » : les lignes et le total du serveur, aux
/// mêmes définitions que son PDF.
class PayrollStaffTable extends StatelessWidget {
  final PayrollDashboardCurrency section;

  /// La page affichée ; le total porte sur toute la liste.
  final List<PayrollDashboardRow> rows;
  final bool validated;
  final ValueChanged<PayrollDashboardRow> onOpen;

  const PayrollStaffTable({
    super.key,
    required this.section,
    required this.rows,
    required this.validated,
    required this.onOpen,
  });

  String _money(int cents) => PayrollLabels.money(cents, section.currency);

  String _minus(int cents) =>
      PayrollDashboardLabels.minus(cents, section.currency);

  Color _dueInk(int cents) =>
      validated && cents > 0 ? AppColors.error : AppColors.financeInk;

  Widget _status(AppLocalizations l10n, PayrollDashboardRow row) {
    final status = PayrollDashboardLabels.status(l10n, row);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: PayrollDashPill(
        label: status.label,
        icon: status.icon,
        ink: status.ink,
        soft: status.soft,
        outlined: true,
      ),
    );
  }

  Widget _arrears(AppLocalizations l10n, int cents) => Text(
    l10n.payrollTbPlusArrears(_money(cents)),
    textAlign: TextAlign.end,
    style: AppTypography.labelSmall.copyWith(
      color: AppColors.presenceMarkLateInk,
      fontWeight: FontWeight.w600,
    ),
  );

  @override
  Widget build(BuildContext context) =>
      PayrollWindow.isNarrow(context) ? _cards(context) : _table(context);

  Text _totalLabel(AppLocalizations l10n) => Text(
    l10n.payrollTbTotal(section.rows.length),
    style: AppTypography.finance.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _table(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final roomy = box.maxWidth >= AppDimensions.payrollTbRoomy;
      final amount = roomy ? 118.0 : 96.0;
      final widths = <double?>[
        null,
        for (var i = 0; i < 5; i++) amount,
        roomy ? 140 : 124,
        AppDimensions.minTouchTarget,
      ];
      final none = l10n.payrollNoValue;
      final totals = section.totals;
      return PayrollDashTable(
        minWidth: AppDimensions.payrollTbStaffMinWidth,
        widths: widths,
        endAligned: const {1, 2, 3, 4, 5},
        headers: [
          l10n.payrollColAgent,
          l10n.payrollDashColPlanned,
          l10n.payrollDashColDeductions,
          l10n.payrollDashColNet,
          l10n.payrollDashColReceived,
          l10n.payrollDashColRemaining,
          l10n.payrollTbColStatus,
          '',
        ],
        rowCount: rows.length,
        row: (context, index) {
          final row = rows[index];
          return PayrollDashTable.rowOf(
            id: row.staffMemberId,
            index: index,
            widths: widths,
            onTap: () => onOpen(row),
            cells: [
              PayrollDashName(
                staffMemberId: row.staffMemberId,
                fullName: row.fullName,
                detail: row.jobTitle,
              ),
              PayrollDashTable.figure(
                _money(row.plannedInCents),
                color: AppColors.textSecondary,
              ),
              PayrollDashTable.figure(
                row.deductionsInCents == 0
                    ? none
                    : _minus(row.deductionsInCents),
                color: row.deductionsInCents == 0
                    ? AppColors.textMutedAa
                    : AppColors.error,
                strong: row.deductionsInCents > 0,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PayrollDashTable.figure(_money(row.netInCents), strong: true),
                  if (row.arrearsInCents > 0)
                    _arrears(l10n, row.arrearsInCents),
                ],
              ),
              PayrollDashTable.figure(
                row.receivedInCents == 0 ? none : _money(row.receivedInCents),
                color: row.receivedInCents == 0
                    ? AppColors.textMutedAa
                    : AppColors.gestureOk,
                strong: row.receivedInCents > 0,
              ),
              PayrollDashTable.figure(
                row.remainingInCents == 0 ? none : _money(row.remainingInCents),
                color: row.remainingInCents == 0
                    ? AppColors.textMutedAa
                    : _dueInk(row.remainingInCents),
                strong: true,
              ),
              _status(l10n, row),
              PayrollDashTable.eye(
                l10n.payrollTbOpenPayslip(row.fullName),
                () => onOpen(row),
              ),
            ],
          );
        },
        total: totals == null
            ? null
            : [
                _totalLabel(l10n),
                PayrollDashTable.figure(
                  _money(totals.plannedInCents),
                  strong: true,
                ),
                PayrollDashTable.figure(
                  _minus(totals.deductionsInCents),
                  color: AppColors.error,
                  strong: true,
                ),
                PayrollDashTable.figure(
                  _money(totals.netInCents),
                  strong: true,
                ),
                PayrollDashTable.figure(
                  _money(totals.receivedInCents),
                  color: AppColors.gestureOk,
                  strong: true,
                ),
                PayrollDashTable.figure(
                  _money(totals.remainingInCents),
                  color: _dueInk(totals.remainingInCents),
                  strong: true,
                ),
                const SizedBox.shrink(),
                const SizedBox.shrink(),
              ],
      );
    },
  );

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totals = section.totals;
    return PayrollDashCards(
      rowCount: rows.length,
      card: (context, index) {
        final row = rows[index];
        return PayrollDashCards.cardOf(
          id: row.staffMemberId,
          index: index,
          semanticsHint: l10n.payrollTbOpenPayslip(row.fullName),
          onTap: () => onOpen(row),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PayrollDashName(
                      staffMemberId: row.staffMemberId,
                      fullName: row.fullName,
                      detail: row.jobTitle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PayrollDashTable.figure(
                        _money(row.netInCents),
                        strong: true,
                      ),
                      if (row.deductionsInCents > 0)
                        Text(
                          _minus(row.deductionsInCents),
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _status(l10n, row),
                  if (row.arrearsInCents > 0)
                    _arrears(l10n, row.arrearsInCents),
                  if (validated && row.remainingInCents > 0)
                    Text(
                      l10n.payrollTbLeft(_money(row.remainingInCents)),
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
      total: totals == null
          ? null
          : Row(
              children: [
                Expanded(child: _totalLabel(l10n)),
                PayrollDashTable.figure(
                  _money(totals.netInCents),
                  strong: true,
                ),
              ],
            ),
    );
  }
}
