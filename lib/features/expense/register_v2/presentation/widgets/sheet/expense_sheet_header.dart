import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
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
    final soft = AppColors.textOnDark.withValues(alpha: 0.8);
    return EteeloDialogDarkHeader(
      eyebrow: declaration
          ? l10n.depSheetDeclaration(number, typeLabel)
          : l10n.depSheetRequest(number, typeLabel),
      uppercaseEyebrow: false,
      title: expense.title,
      titleMaxLines: 3,
      onClose: onClose,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            declaration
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
            style: AppTypography.bodySmall.copyWith(color: soft),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [_amount(l10n, soft), _state(l10n, soft)],
          ),
        ],
      ),
    );
  }

  Widget _amount(AppLocalizations l10n, Color soft) {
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
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (usd != null)
                Text(
                  l10n.expenseUsdEquivalentOfDay(ExpenseMoneyText.usd(usd)),
                  style: AppTypography.bodySmall.copyWith(color: soft),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _state(AppLocalizations l10n, Color soft) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          ExpenseStatusBadge.of(expense),
          ExpenseVisaBadge(expense: expense, small: false),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(_say(l10n), style: AppTypography.bodySmall.copyWith(color: soft)),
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
