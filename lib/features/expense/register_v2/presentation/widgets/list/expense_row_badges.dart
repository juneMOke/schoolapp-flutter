import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_status_badge.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les badges d'une ligne, puis son attente (« depuis 8 jours · 1 relance »).
class ExpenseRowBadges extends StatelessWidget {
  final Expense expense;
  final ExpenseRowScope scope;

  const ExpenseRowBadges({
    super.key,
    required this.expense,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final age = ExpenseAge.of(expense, today: scope.today);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (expense.isWithdrawn)
          ExpenseNeutralBadge(icon: Icons.block, label: l10n.depRegCancelled)
        else
          ExpenseStatusBadge.of(expense, small: true),
        if (!expense.isWithdrawn) ExpenseVisaBadge(expense: expense),
        if (scope.isOffExpense(expense))
          ExpenseNeutralBadge(
            icon: Icons.swap_horiz_rounded,
            label: l10n.depRegOffExpense,
          ),
        if (expense.selfApproved)
          ExpenseNeutralBadge(
            icon: Icons.verified_user_outlined,
            label: l10n.depRegSelfApproved,
          ),
        ExpenseSyncBadge(expense: expense),
        if (age != null && !expense.isWithdrawn)
          ExpenseAgeLabel(age: age, reminders: expense.reminderCount),
      ],
    );
  }
}

/// L'attente d'une dépense : grise, or dès 3 jours, rouge dès 7.
class ExpenseAgeLabel extends StatelessWidget {
  final ExpenseAge age;
  final int reminders;

  const ExpenseAgeLabel({
    super.key,
    required this.age,
    required this.reminders,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = switch (age.level) {
      ExpenseAgeLevel.late => AppColors.feeStatusDue,
      ExpenseAgeLevel.notice => AppColors.feeStatusPartialInk,
      ExpenseAgeLevel.recent => AppColors.textMutedAa,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          age.isLate ? Icons.warning_amber_rounded : Icons.schedule,
          size: AppDimensions.expenseStatusIconSizeSmall,
          color: ink,
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            [
              age.days == 0
                  ? l10n.expenseQueueWaitingToday
                  : l10n.expenseQueueWaitingDays(age.days),
              if (reminders > 0) l10n.expenseQueueReminderCount(reminders),
            ].join(' · '),
            style: AppTypography.bodySmall.copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}

/// Un badge gris : hors dépenses, auto-approuvée, annulée.
class ExpenseNeutralBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const ExpenseNeutralBadge({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.depDayTrack,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: AppColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppDimensions.expenseStatusIconSizeSmall,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
