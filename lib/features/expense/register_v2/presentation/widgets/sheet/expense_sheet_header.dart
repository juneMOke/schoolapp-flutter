import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_split_wrap.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_money.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_type_visuals.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_status_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la fiche : qui, quand, combien, où ça en est.
class ExpenseSheetHeader extends StatelessWidget {
  final Expense expense;
  final ExpenseType? type;
  final ExpenseUsdReader reader;
  final VoidCallback onClose;

  const ExpenseSheetHeader({
    super.key,
    required this.expense,
    required this.type,
    required this.reader,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final declaration = expense.isDeclaration;
    final number = expense.number ?? l10n.expenseDetailNumberPending;
    final typeLabel = type?.label ?? l10n.expenseTypeUnknown;
    final who = expense.recordedByName ?? l10n.expenseNoValue;
    return ExpenseDialogHeader(
      glow: declaration || expense.status != ExpenseStatus.pending
          ? null
          : AppColors.orDoux,
      eyebrow: declaration
          ? l10n.depSheetDeclaration(number, typeLabel)
          : l10n.depSheetRequest(number, typeLabel),
      title: expense.title,
      onClose: onClose,
      hint: declaration
          ? l10n.depSheetDeclaredBy(
              who,
              dates.formatFullDate(expense.paidOn ?? expense.expenseDate),
            )
          : l10n.depSheetRequestedBy(
              who,
              dates.formatFullDate(
                expense.submittedAt?.toLocal() ?? expense.expenseDate,
              ),
            ),
      bottom: ExpenseSplitWrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        start: _amount(l10n),
        end: _state(l10n),
      ),
    );
  }

  Widget _amount(AppLocalizations l10n) {
    final usd = ExpenseMoneyText.showsUsdEquivalent(expense.currency)
        ? reader.usdCentsOf(expense.money)
        : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimensions.depSheetMedallion,
          height: AppDimensions.depSheetMedallion,
          decoration: BoxDecoration(
            color: AppColors.textOnDark.withValues(alpha: 0.12),
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: AppColors.textOnDark.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(
            type == null
                ? ExpenseTypeVisuals.fallbackIcon
                : ExpenseTypeVisuals.icon(type!.icon),
            color: AppColors.textOnDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                MoneyFormat.compact(expense.money),
                style: AppTypography.depDialogAmount,
              ),
              if (usd != null)
                Text(
                  l10n.expenseUsdEquivalentOfDay(ExpenseMoneyText.usd(usd)),
                  style: ExpenseDialogHeader.soft,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _state(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brPill,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs - 1),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ExpenseStatusBadge.of(expense, small: true),
              if (expense.visaStatus != null)
                ExpenseVisaBadge(expense: expense),
            ],
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(_say(l10n), style: ExpenseDialogHeader.soft),
    ],
  );

  String _say(AppLocalizations l10n) {
    if (expense.isCancelledDeclaration || expense.isWithdrawn) {
      return l10n.depSheetSayCancelled;
    }
    return switch (expense.visaStatus) {
      ExpenseVisaStatus.pending => l10n.depSheetSayToVisa,
      ExpenseVisaStatus.flagged => l10n.depSheetSayFlagged,
      ExpenseVisaStatus.visaed => l10n.depSheetSayEndorsed,
      null => switch (expense.status) {
        ExpenseStatus.pending => l10n.depSheetSayPending,
        ExpenseStatus.approved => l10n.depSheetSayApproved,
        ExpenseStatus.paid => l10n.depSheetSayPaid,
        ExpenseStatus.refused => l10n.depSheetSayRefused,
        ExpenseStatus.retracted => l10n.depSheetSayRetracted,
      },
    };
  }
}
