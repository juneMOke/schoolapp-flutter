import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_reference_row.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La récurrence, sur la fiche de toute dépense de la série.
class ExpenseSheetRecurrence extends StatelessWidget {
  final Expense expense;

  /// `null` : cochée ici, pas encore ouverte par le serveur.
  final ExpenseRecurrenceSeries? series;
  final VoidCallback? onStop;

  const ExpenseSheetRecurrence({
    super.key,
    required this.expense,
    required this.series,
    this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = this.series;
    final frequency = series?.recurrence.frequency ?? expense.recurrenceWanted;
    if (frequency == null) return const SizedBox.shrink();
    final stopped = series?.recurrence.isStopped ?? false;
    final due = expense.recurrenceDueDate;
    final next = series?.nextDueDate;
    final rows = <(String, String)>[
      (l10n.depRecRhythm, ExpenseRecurrenceLabels.rhythm(l10n, frequency)),
      // L'origine règle sa propre date : elle n'apprend rien.
      if (due != null && series?.origin.id != expense.id)
        (l10n.depRecDue, ExpenseRecurrenceLabels.day(context, due)),
      if (series == null)
        (l10n.depRecState, l10n.depRecSending)
      else if (stopped)
        (l10n.depRecState, l10n.depRecIsStopped)
      else if (next != null)
        (l10n.depRecNextLabel, ExpenseRecurrenceLabels.day(context, next)),
    ];
    final stop = onStop;
    return ExpenseSheetCard(
      icon: Icons.event_repeat_outlined,
      title: l10n.depRecSwitch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed)
            ExpenseDetailReferenceRow(
              label: row.$1,
              value: row.$2,
              last: index == rows.length - 1,
            ),
          if (stop != null && series != null && !stopped)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: stop,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  foregroundColor: AppColors.error,
                ),
                child: Text(l10n.depRecStop),
              ),
            ),
        ],
      ),
    );
  }
}
