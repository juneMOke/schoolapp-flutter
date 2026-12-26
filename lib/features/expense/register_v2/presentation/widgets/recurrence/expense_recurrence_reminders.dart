import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/recurrence/expense_recurrence_reminder_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les échéances à préparer, en tête du Registre : la plus ancienne d'abord,
/// trois au plus avant « Voir les autres ».
class ExpenseRecurrenceReminders extends StatefulWidget {
  final List<ExpenseRecurrenceSeries> series;
  final DateTime today;
  final void Function(ExpenseRecurrenceSeries series) onPrepare;
  final void Function(ExpenseRecurrenceSeries series) onSkip;

  /// `null` pour une série que ce compte ne peut pas arrêter.
  final VoidCallback? Function(ExpenseRecurrenceSeries series) stopOf;

  const ExpenseRecurrenceReminders({
    super.key,
    required this.series,
    required this.today,
    required this.onPrepare,
    required this.onSkip,
    required this.stopOf,
  });

  static const int _shown = 3;

  @override
  State<ExpenseRecurrenceReminders> createState() =>
      _ExpenseRecurrenceRemindersState();
}

class _ExpenseRecurrenceRemindersState
    extends State<ExpenseRecurrenceReminders> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = widget.series;
    final hidden = series.length - ExpenseRecurrenceReminders._shown;
    final shown = _all
        ? series
        : series.take(ExpenseRecurrenceReminders._shown).toList();
    return ExpenseSheetCard(
      icon: Icons.event_repeat_outlined,
      title: l10n.depRecDueTitle(series.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in shown.indexed) ...[
            if (index > 0)
              const Divider(height: AppSpacing.lg, color: AppColors.border),
            ExpenseRecurrenceReminderRow(
              series: item,
              today: widget.today,
              onPrepare: () => widget.onPrepare(item),
              onSkip: () => widget.onSkip(item),
              onStop: widget.stopOf(item),
            ),
          ],
          if (hidden > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _all = !_all),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  foregroundColor: AppColors.bleuArdoise,
                ),
                child: Text(_all ? l10n.depRecLess : l10n.depRecMore(hidden)),
              ),
            ),
        ],
      ),
    );
  }
}
