import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_gesture_access.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les actions d'une ligne : ce que l'état, le demandeur **et** le droit
/// permettent, puis « Dupliquer » (pas sur téléphone) et l'œil.
class ExpenseRowActionsV2 extends StatelessWidget {
  final Expense expense;
  final ExpenseRowScope scope;
  final bool compact;

  const ExpenseRowActionsV2({
    super.key,
    required this.expense,
    required this.scope,
    this.compact = false,
  });

  static (IconData, Color) _look(ExpenseRowAct act) => switch (act) {
    ExpenseRowAct.approve => (Icons.how_to_reg_outlined, AppColors.bleuArdoise),
    ExpenseRowAct.refuse => (Icons.cancel_outlined, AppColors.feeStatusDue),
    ExpenseRowAct.pay => (Icons.check_rounded, AppColors.feeStatusPaid),
    ExpenseRowAct.visa => (Icons.approval_outlined, AppColors.feeStatusPartial),
    ExpenseRowAct.remind => (
      Icons.notifications_active_outlined,
      AppColors.feeStatusPartial,
    ),
    ExpenseRowAct.correct => (Icons.edit_outlined, AppColors.bleuArdoise),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      alignment: WrapAlignment.end,
      children: [
        for (final act in scope.actsOn(expense))
          PermissionGate.access(
            expenseGestureAccess(act.gesture),
            child: ExpenseRowButton(
              icon: _look(act).$1,
              color: _look(act).$2,
              tooltip: act.needsNetwork && !scope.online
                  ? l10n.depRegNeedsNetwork
                  : expenseGestureLabel(l10n, act.gesture),
              onPressed: act.needsNetwork && !scope.online
                  ? null
                  : () => scope.onAct(expense, act),
            ),
          ),
        if (!compact && scope.canDuplicate(expense))
          PermissionGate.access(
            kExpenseWriteAccess,
            child: ExpenseRowButton(
              icon: Icons.copy_outlined,
              color: AppColors.bleuArdoise,
              tooltip: l10n.expenseActionDuplicate,
              onPressed: () => scope.onDuplicate(expense),
            ),
          ),
        ExpenseRowButton(
          icon: Icons.visibility_outlined,
          color: AppColors.bleuArdoise,
          fill: AppColors.depFilterOn,
          tooltip: l10n.depRegOpen,
          onPressed: () => scope.onOpen(expense),
        ),
      ],
    );
  }
}

/// Face de 34, cible de 48.
class ExpenseRowButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color fill;
  final String tooltip;
  final VoidCallback? onPressed;
  final double face;

  const ExpenseRowButton({
    super.key,
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
    this.fill = AppColors.surfaceRaised,
    this.face = AppDimensions.depRowActionFace,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(
      width: AppDimensions.depRowActionSize,
      height: AppDimensions.depRowActionSize,
    ),
    icon: Container(
      width: face,
      height: face,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(
        icon,
        size: AppDimensions.depRowActionIcon,
        color: onPressed == null ? AppColors.borderStrong : color,
      ),
    ),
  );
}
