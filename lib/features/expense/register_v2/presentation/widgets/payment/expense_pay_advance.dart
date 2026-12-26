import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une avance au personnel demande de plus (B6) : la preuve, selon la
/// source choisie, et la paie de la première retenue.
class ExpensePayAdvance extends StatelessWidget {
  final bool cash;
  final bool acknowledged;
  final TextEditingController reference;
  final List<String> months;
  final String month;
  final String Function(String month) monthLabel;
  final ValueChanged<bool> onAcknowledged;
  final VoidCallback onReferenceChanged;
  final ValueChanged<String> onMonth;

  const ExpensePayAdvance({
    super.key,
    required this.cash,
    required this.acknowledged,
    required this.reference,
    required this.months,
    required this.month,
    required this.monthLabel,
    required this.onAcknowledged,
    required this.onReferenceChanged,
    required this.onMonth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpenseSheetCard(
      icon: Icons.badge_outlined,
      title: l10n.depPayAdvance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cash)
            CheckboxListTile(
              value: acknowledged,
              onChanged: (value) => onAcknowledged(value ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.expenseAdvancePayAcknowledged),
            )
          else
            EteeloTextInput(
              controller: reference,
              label: l10n.expenseAdvancePayReference,
              required: true,
              capitalization: EteeloTextCapitalization.none,
              onChanged: (_) => onReferenceChanged(),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.expenseAdvancePayFirstMonth,
            style: AppTypography.labelLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in months)
                EteeloFilterChip(
                  label: monthLabel(value),
                  selected: value == month,
                  color: AppColors.terreCuite,
                  soft: AppColors.terreCuiteSoft,
                  ink: AppColors.terreCuiteDark,
                  onTap: () => onMonth(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
