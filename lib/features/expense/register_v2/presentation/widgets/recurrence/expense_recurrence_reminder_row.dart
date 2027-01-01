import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une échéance : quoi, combien la dernière fois, quand, et les trois gestes.
class ExpenseRecurrenceReminderRow extends StatelessWidget {
  final ExpenseRecurrenceSeries series;
  final ExpenseType? type;
  final DateTime today;
  final VoidCallback onPrepare;
  final VoidCallback onSkip;
  final VoidCallback? onStop;

  const ExpenseRecurrenceReminderRow({
    super.key,
    required this.series,
    required this.type,
    required this.today,
    required this.onPrepare,
    required this.onSkip,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm + 2,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final what = _what(context);
        final acts = _acts(context);
        return box.maxWidth <
                MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.depReminderRow)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  what,
                  acts,
                ],
              )
            : Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: what),
                  acts,
                ],
              );
      },
    ),
  );

  Widget _what(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final due = series.nextDueDate!;
    final late = due.isBefore(today);
    return Row(
      children: [
        ExpenseTypeMedallion(
          type: type,
          size: AppDimensions.depReminderMedallion,
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs / 2,
            children: [
              Text(
                series.model.title,
                style: AppTypography.depAction.copyWith(
                  fontSize: 13.5,
                  color: AppColors.bleuProfond,
                ),
              ),
              Text(
                l10n.depRecRowDue(
                  ExpenseRecurrenceLabels.rhythm(
                    l10n,
                    series.recurrence.frequency,
                  ),
                  [
                    MaterialLocalizations.of(context).formatCompactDate(due),
                    if (late)
                      ExpenseRecurrenceLabels.distance(l10n, due, today),
                  ].join(', '),
                  ExpenseMoneyText.of(series.model),
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: late
                      ? AppColors.feeStatusPartialInk
                      : AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _acts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm + 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (onStop case final stop?)
          TextButton(
            onPressed: stop,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              foregroundColor: AppColors.error,
              textStyle: AppTypography.depControl,
            ),
            child: Text(l10n.depRecStop),
          ),
        ExpensePillButton(label: l10n.depRecSkip, onPressed: onSkip),
        ExpensePillButton(
          label: l10n.depRecPrepare,
          icon: Icons.send_outlined,
          primary: true,
          onPressed: onPrepare,
        ),
      ],
    );
  }
}
