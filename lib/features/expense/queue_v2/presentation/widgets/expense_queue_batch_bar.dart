import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_reason.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : ce qui est coché, et les deux décisions. « Refuser » demande un
/// motif commun, inscrit dans chaque fil (R6).
class ExpenseQueueBatchBar extends StatefulWidget {
  final List<Expense> selected;
  final Map<String, ExpenseTally> totals;

  /// Décider exige le réseau.
  final bool online;
  final VoidCallback onClear;
  final void Function(ExpenseGesture gesture, String note) onDecide;

  const ExpenseQueueBatchBar({
    super.key,
    required this.selected,
    required this.totals,
    required this.online,
    required this.onClear,
    required this.onDecide,
  });

  @override
  State<ExpenseQueueBatchBar> createState() => _ExpenseQueueBatchBarState();
}

class _ExpenseQueueBatchBarState extends State<ExpenseQueueBatchBar> {
  bool _refusing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = widget.selected.length;
    final offline = widget.online ? null : l10n.depRegNeedsNetwork;
    return EtRiseIn(
      offset: const Offset(0, AppDimensions.finBillRise),
      duration: AppMotion.emphasis,
      child: Container(
        margin: const EdgeInsets.only(top: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.depFilterOn,
          borderRadius: AppRadius.brCard,
          border: Border.all(color: AppColors.borderStrong),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                Text(
                  '${l10n.expenseQueueSelected(count)} · '
                  '${ExpenseRegisterLabels.tallies(widget.totals)}',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ExpenseDialogCancel(
                      label: l10n.expenseQueueDeselect,
                      onPressed: widget.onClear,
                    ),
                    ExpensePillButton.row(
                      ink: AppColors.feeStatusDue,
                      label: l10n.expenseGestureRefuse,
                      icon: Icons.cancel_outlined,
                      tooltip: offline,
                      onPressed: widget.online
                          ? () => setState(() => _refusing = true)
                          : null,
                    ),
                    ExpensePillButton.row(
                      primary: true,
                      label: l10n.expenseGestureApprove,
                      icon: Icons.how_to_reg_outlined,
                      tooltip: offline,
                      onPressed: widget.online
                          ? () => widget.onDecide(ExpenseGesture.approve, '')
                          : null,
                    ),
                  ],
                ),
              ],
            ),
            if (_refusing)
              EtRiseIn(
                offset: const Offset(0, AppDimensions.finBillRise),
                duration: AppMotion.emphasis,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: ExpenseSheetReason(
                    gesture: ExpenseGesture.refuse,
                    title: l10n.depValBatchReason(count),
                    hint: l10n.expenseQueueBatchReasonHint,
                    missing: l10n.expenseRefusalReasonMissing,
                    onCancel: () => setState(() => _refusing = false),
                    onConfirm: (reason) {
                      if (!widget.online) return;
                      setState(() => _refusing = false);
                      widget.onDecide(ExpenseGesture.refuse, reason);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
