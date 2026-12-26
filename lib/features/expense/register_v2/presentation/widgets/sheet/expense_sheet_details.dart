import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_reference_row.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les détails : la justification, puis les références. Une référence que la
/// dépense n'a pas ne prend pas de ligne.
class ExpenseSheetDetails extends StatelessWidget {
  final Expense expense;
  final ExpenseType? type;

  const ExpenseSheetDetails({
    super.key,
    required this.expense,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final description = expense.description;
    final supplier = expense.supplier;
    final paidOn = expense.paidOn;
    final advance = expense.staffAdvance;
    final reason = SalaryAdvanceReason.fromWire(advance?.reason);
    final anyway = expense.insufficientFundsReason;
    final rows = <(String, String)>[
      (l10n.expenseDetailType, type?.label ?? l10n.expenseTypeUnknown),
      if (supplier != null) (l10n.expenseDetailSupplier, supplier),
      (
        l10n.expenseDetailFunding,
        expenseFundingLabel(l10n, expense.fundingSource),
      ),
      (
        l10n.expenseDetailRecordedBy,
        expense.recordedByName ?? l10n.expenseNoValue,
      ),
      (l10n.expenseDetailDate, dates.formatFullDate(expense.expenseDate)),
      if (expense.isPaid && paidOn != null)
        (l10n.expenseDetailPaidOn, dates.formatFullDate(paidOn)),
      if (advance != null) ...[
        (
          l10n.depSheetAdvanceKind,
          advance.kind == ExpenseStaffAdvanceKind.loan
              ? l10n.depSheetAdvanceLoan(advance.installments)
              : l10n.depSheetAdvanceOnce,
        ),
        if (reason != null)
          (
            l10n.depSheetAdvanceReason,
            [
              PayrollLabels.reason(l10n, reason),
              ?advance.reasonDetail,
            ].join(' · '),
          ),
        if (advance.firstMonth case final month?)
          (l10n.depSheetAdvanceFirst, PayrollLabels.month(context, month)),
      ],
      if (anyway != null) (l10n.depSheetPaidAnyway, anyway),
    ];
    return ExpenseSheetCard(
      icon: Icons.description_outlined,
      title: l10n.depSheetDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            description ?? l10n.expenseDetailNoDescription,
            style: AppTypography.bodyMedium.copyWith(
              color: description == null
                  ? AppColors.textMuted
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < rows.length; i++)
            ExpenseDetailReferenceRow(
              label: rows[i].$1,
              value: rows[i].$2,
              last: i == rows.length - 1,
            ),
        ],
      ),
    );
  }
}
