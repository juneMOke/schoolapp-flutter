import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_model.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/form/expense_amount_fields.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_balance.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Combien, d'où et à qui.
class ExpenseFormMoney extends StatelessWidget {
  final ExpenseFormModel form;
  final ExchangeRate? rate;
  final bool declaring;
  final bool bankDeposit;
  final Key? amountKey;
  final bool amountMissing;
  final Future<int?> Function(String currency)? cashBalance;
  final VoidCallback onChanged;

  const ExpenseFormMoney({
    super.key,
    required this.form,
    required this.rate,
    required this.declaring,
    required this.bankDeposit,
    required this.amountKey,
    required this.amountMissing,
    required this.cashBalance,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cashBalance = this.cashBalance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseAmountFields(
          key: amountKey,
          controller: form.amount,
          currency: form.currency,
          currencies: form.currencies,
          rate: rate,
          touched: amountMissing,
          requiredMessage: declaring
              ? l10n.depFormAmountPaidRequired
              : l10n.depFormAmountRequired,
          onCurrencyChanged: (value) {
            form.chooseCurrency(value);
            onChanged();
          },
          onAmountChanged: onChanged,
        ),
        const SizedBox(height: AppSpacing.md),
        if (bankDeposit)
          Text(
            l10n.depFormDeposit,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          EteeloSelectInput<ExpenseFundingSource>(
            label: declaring ? l10n.depFormFundingPaid : l10n.depFormFunding,
            value: form.funding,
            items: [
              for (final source in ExpenseFundingSource.values)
                EteeloSelectItem(
                  value: source,
                  label: expenseFundingLabel(l10n, source),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;
              form.funding = value;
              onChanged();
            },
          ),
        if (declaring &&
            cashBalance != null &&
            form.funding == ExpenseFundingSource.cash) ...[
          const SizedBox(height: AppSpacing.xs),
          ExpenseFormBalance(
            currency: form.currency,
            amountInCents: form.cents,
            read: cashBalance,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        EteeloTextInput(
          controller: form.supplier,
          label: l10n.expenseFormSupplier,
          placeholder: l10n.expenseFormSupplierPlaceholder,
        ),
      ],
    );
  }
}
