import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une échéance : quoi, combien la dernière fois, quand, et les trois gestes.
class ExpenseRecurrenceReminderRow extends StatelessWidget {
  final ExpenseRecurrenceSeries series;
  final DateTime today;
  final VoidCallback onPrepare;
  final VoidCallback onSkip;
  final VoidCallback? onStop;

  const ExpenseRecurrenceReminderRow({
    super.key,
    required this.series,
    required this.today,
    required this.onPrepare,
    required this.onSkip,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final what = _what(context);
      final acts = _acts(context);
      return box.maxWidth <
              MediaQuery.textScalerOf(
                context,
              ).scale(AppBreakpoints.detailCompactMax)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [what, acts],
            )
          : Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(child: what),
                acts,
              ],
            );
    },
  );

  Widget _what(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final due = series.nextDueDate!;
    final late = due.isBefore(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.depRecRow(series.model.title, ExpenseMoneyText.of(series.model)),
          style: AppTypography.labelLarge,
        ),
        Text(
          l10n.depRecRowDue(
            ExpenseRecurrenceLabels.rhythm(l10n, series.recurrence.frequency),
            ExpenseRecurrenceLabels.day(context, due),
            ExpenseRecurrenceLabels.distance(l10n, due, today),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: late
                ? AppColors.feeStatusPartialInk
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _acts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget link(String label, VoidCallback onPressed, Color color) =>
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
            foregroundColor: color,
          ),
          child: Text(label),
        );
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        EteeloButton.secondary(
          label: l10n.depRecPrepare,
          onPressed: onPrepare,
          fullWidth: false,
        ),
        link(l10n.depRecSkip, onSkip, AppColors.bleuArdoise),
        if (onStop case final stop?)
          link(l10n.depRecStop, stop, AppColors.error),
      ],
    );
  }
}
