import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_split_wrap.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_scope.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_badges.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une demande (R5) : case, rubrique, qui et combien, son attente, et les
/// deux décisions — ou, pour son auteur sans droit de décider, ses gestes.
class ExpenseQueueRow extends StatelessWidget {
  final Expense expense;
  final ExpenseQueueScope scope;
  final bool wide;

  const ExpenseQueueRow({
    super.key,
    required this.expense,
    required this.scope,
    required this.wide,
  });

  bool get _selected => scope.selection.contains(expense.id);

  @override
  Widget build(BuildContext context) {
    final edge = switch (scope.ageOf(expense)?.level) {
      ExpenseAgeLevel.late => AppColors.feeStatusDue,
      ExpenseAgeLevel.notice => AppColors.orDoux,
      _ => Colors.transparent,
    };
    return Material(
      color: _selected ? AppColors.depFilterOn : AppColors.surfaceRaised,
      child: InkWell(
        onTap: () => scope.onOpen(expense),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: edge, width: AppDimensions.depRowEdge),
              bottom: const BorderSide(color: AppColors.border),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: wide ? _columns(context) : _card(context),
          ),
        ),
      ),
    );
  }

  Widget _columns(BuildContext context) => Row(
    children: [
      ..._lead(context),
      Expanded(child: _identity(context, 1)),
      const SizedBox(width: AppSpacing.md),
      _amount(),
      const SizedBox(width: AppSpacing.md),
      SizedBox(width: AppDimensions.depQueueAgeWidth, child: _age()),
      _actions(context),
    ],
  );

  Widget _card(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._lead(context),
          Expanded(child: _identity(context, 2)),
          const SizedBox(width: AppSpacing.sm),
          _amount(),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      ExpenseSplitWrap(
        spacing: AppSpacing.sm,
        runSpacing: 0,
        start: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
          child: _age(),
        ),
        end: _actions(context),
      ),
    ],
  );

  List<Widget> _lead(BuildContext context) => [
    if (scope.canDecide)
      SizedBox.square(
        dimension: AppDimensions.minTouchTarget,
        child: Checkbox(
          value: _selected,
          semanticLabel: AppLocalizations.of(
            context,
          )!.depValSelectOne(expense.number ?? expense.title),
          onChanged: (_) => scope.onSelect(expense.id),
        ),
      ),
    ExpenseTypeMedallion(
      type: scope.types[expense.typeId],
      size: AppDimensions.depRowMedallion,
    ),
    const SizedBox(width: AppSpacing.md),
  ];

  Widget _identity(BuildContext context, int maxLines) {
    final l10n = AppLocalizations.of(context)!;
    final by = expense.recordedByName;
    final type = scope.types[expense.typeId];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          expense.title,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.depAction.copyWith(color: AppColors.financeInk),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          [
            expense.number ?? l10n.expenseNumberPending,
            if (by != null) scope.isMine(expense) ? l10n.depValYou(by) : by,
            type?.shortLabel ?? l10n.expenseTypeUnknown,
            if (expense.reminderCount > 0)
              l10n.depValRemindedTimes(expense.reminderCount),
          ].join(' · '),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    );
  }

  Widget _amount() => Text(
    ExpenseRegisterLabels.amount(expense.amountInCents, expense.currency),
    style: AppTypography.depAction.copyWith(
      fontSize: 14.5,
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  Widget _age() {
    final age = scope.ageOf(expense);
    return age == null
        ? const SizedBox.shrink()
        : ExpenseAgeLabel(age: age, reminders: expense.reminderCount);
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offline = scope.online ? null : l10n.depRegNeedsNetwork;
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.tight,
      children: [
        if (scope.canDecide) ...[
          if (wide)
            ExpensePillButton.row(
              ink: AppColors.feeStatusDue,
              label: l10n.expenseGestureRefuse,
              icon: Icons.cancel_outlined,
              tooltip: offline,
              onPressed: scope.online
                  ? () => scope.onOpen(expense, refusing: true)
                  : null,
            )
          else
            ExpenseRowButton(
              icon: Icons.cancel_outlined,
              color: AppColors.feeStatusDue,
              tooltip: offline ?? l10n.expenseGestureRefuse,
              onPressed: scope.online
                  ? () => scope.onOpen(expense, refusing: true)
                  : null,
            ),
          ExpensePillButton.row(
            primary: true,
            label: l10n.expenseGestureApprove,
            icon: Icons.how_to_reg_outlined,
            tooltip: offline,
            onPressed: scope.online
                ? () => scope.onGesture(expense, ExpenseGesture.approve)
                : null,
          ),
        ] else if (scope.canWrite && scope.isMine(expense)) ...[
          ExpenseRowButton(
            icon: Icons.edit_outlined,
            color: AppColors.bleuArdoise,
            tooltip: l10n.depValEditMine,
            onPressed: () => scope.onEdit(expense),
          ),
          ExpenseRowButton(
            icon: Icons.notifications_active_outlined,
            color: AppColors.feeStatusPartial,
            tooltip: l10n.expenseGestureRemind,
            onPressed: () => scope.onGesture(expense, ExpenseGesture.remind),
          ),
          ExpenseRowButton(
            icon: Icons.undo_rounded,
            color: AppColors.bleuArdoise,
            tooltip: l10n.depValRetractMine,
            onPressed: () => scope.onGesture(expense, ExpenseGesture.retract),
          ),
        ],
        ExpenseRowButton(
          face: AppDimensions.depRowButton,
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
