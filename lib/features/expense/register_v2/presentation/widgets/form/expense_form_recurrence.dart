import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_calendar.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Dépense récurrente » : la case, puis le rythme et la première échéance.
/// Rien ne se paie seul : l'échéance rappelle, l'agent prépare la demande.
class ExpenseFormRecurrence extends StatelessWidget {
  final ExpenseRecurrenceFrequency? frequency;

  /// La date de la dépense, d'où partent les échéances.
  final DateTime date;
  final ValueChanged<ExpenseRecurrenceFrequency?> onChanged;

  const ExpenseFormRecurrence({
    super.key,
    required this.frequency,
    required this.date,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final frequency = this.frequency;
    final note = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return ExpenseSheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: frequency != null,
              onChanged: (on) =>
                  onChanged(on ? ExpenseRecurrenceFrequency.monthly : null),
              title: Text(l10n.depRecSwitch, style: AppTypography.labelLarge),
              subtitle: Text(l10n.depRecSwitchHint, style: note),
            ),
          ),
          if (frequency != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ExpenseSlidingTabs<ExpenseRecurrenceFrequency>(
              selected: frequency,
              onSelected: onChanged,
              tabs: [
                for (final value in ExpenseRecurrenceFrequency.values)
                  ExpenseSlidingTab(
                    value: value,
                    label: ExpenseRecurrenceLabels.rhythm(l10n, value),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.depRecNext(
                ExpenseRecurrenceLabels.day(
                  context,
                  ExpenseRecurrenceCalendar.dueAt(date, frequency, 1),
                ),
              ),
              style: note,
            ),
          ],
        ],
      ),
    );
  }
}
