import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du paiement : quoi, accordé par qui, pour qui, combien.
class ExpensePayHeader extends StatelessWidget {
  final Expense expense;
  final String typeLabel;

  const ExpensePayHeader({
    super.key,
    required this.expense,
    required this.typeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final decidedAt = expense.decidedAt;
    final decidedBy = expense.decidedByName;
    final supplier = expense.supplier;
    final situation = [
      if (decidedBy != null && decidedAt != null)
        l10n.depPayApprovedBy(
          decidedBy,
          MaterialLocalizations.of(
            context,
          ).formatCompactDate(decidedAt.toLocal()),
        ),
      if (supplier != null) l10n.depPayBeneficiary(supplier),
    ].join(' · ');
    return ExpenseDialogHeader(
      eyebrow: l10n.depPayEyebrow(
        expense.number ?? l10n.expenseDetailNumberPending,
        typeLabel,
      ),
      title: expense.title,
      onClose: () => Navigator.of(context).pop(),
      hint: situation.isEmpty ? null : situation,
      bottom: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Text(
            MoneyFormat.compact(expense.money),
            style: AppTypography.depDialogAmount,
          ),
          Text(l10n.depPayToday, style: ExpenseDialogHeader.soft),
        ],
      ),
    );
  }
}
