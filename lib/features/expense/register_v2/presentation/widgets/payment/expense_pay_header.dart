import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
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
    final soft = AppColors.textOnDark.withValues(alpha: 0.8);
    return EteeloDialogDarkHeader(
      eyebrow: l10n.depPayEyebrow(
        expense.number ?? l10n.expenseDetailNumberPending,
        typeLabel,
      ),
      uppercaseEyebrow: false,
      title: expense.title,
      titleMaxLines: 3,
      onClose: () => Navigator.of(context).pop(),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (situation.isNotEmpty)
            Text(
              situation,
              style: AppTypography.bodySmall.copyWith(color: soft),
            ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                MoneyFormat.compact(expense.money),
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.depPayToday,
                style: AppTypography.bodySmall.copyWith(color: soft),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
