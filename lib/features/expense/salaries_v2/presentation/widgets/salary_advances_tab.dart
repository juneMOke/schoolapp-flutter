import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_advance_line.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_cash_panel.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_reconciliation_card.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_advance_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_reconciliation.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_panel.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Avances et caisse » (R8, R9).
class SalaryAdvancesTab extends StatelessWidget {
  final SalariesState state;
  final ValueChanged<SalaryOrder> onOpenOrder;
  final ValueChanged<String> onOpenAgent;

  const SalaryAdvancesTab({
    super.key,
    required this.state,
    required this.onOpenOrder,
    required this.onOpenAgent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = state.view;
    final months = view.reconciliations;
    const gap = SizedBox(height: AppSpacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalaryCashPanel(view: view),
        gap,
        if (months.isNotEmpty) ...[
          SalaryPanel(
            icon: Icons.checklist_rounded,
            ink: AppColors.bleuArdoise,
            soft: AppColors.depFilterOn,
            title: l10n.depSalRecTitle,
            hint: l10n.depSalRecHint,
            child: _months(months),
          ),
          gap,
        ],
        SalaryPanel(
          icon: Icons.volunteer_activism_outlined,
          ink: AppColors.feeStatusPartialInk,
          soft: AppColors.feeStatusPartialSoft,
          title: l10n.depSalAdvTitle,
          hint: l10n.depSalAdvHint,
          child: view.advances.isEmpty
              ? EteeloEmptyResult(
                  medallionIcon: Icons.volunteer_activism_outlined,
                  label: l10n.depSalAdvEmpty,
                  description: l10n.depSalAdvEmptyHint,
                )
              : Material(
                  color: AppColors.surfaceRaised,
                  clipBehavior: Clip.antiAlias,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, flow) in view.advances.indexed) ...[
                        if (i > 0)
                          const Divider(height: 1, color: AppColors.border),
                        _advance(l10n, flow),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _months(List<SalaryReconciliation> months) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpacing.md;
      final columns =
          ((box.maxWidth + gap) / (AppDimensions.depMonthCardMin + gap))
              .floor()
              .clamp(1, 4);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < months.length; i += columns) ...[
            if (i > 0) const SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + columns; j++) ...[
                    if (j > i) const SizedBox(width: gap),
                    Expanded(
                      child: j >= months.length
                          ? const SizedBox.shrink()
                          : SalaryReconciliationCard(
                              reconciliation: months[j],
                              onOpen: () => onOpenOrder(months[j].order),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );

  Widget _advance(AppLocalizations l10n, SalaryAdvanceFlow flow) {
    final id = flow.advance.staffMemberId;
    return InkWell(
      onTap: () => onOpenAgent(id),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            SalaryAvatar(
              member: state.snapshot.member(id),
              id: id,
              sync: flow.advance.syncState,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: SalaryAdvanceLine(flow: flow, name: state.nameOf(id)),
            ),
            const SizedBox(width: AppSpacing.sm),
            ExpenseRowButton(
              icon: Icons.visibility_outlined,
              color: AppColors.bleuArdoise,
              fill: AppColors.depFilterOn,
              tooltip: l10n.depSalOpenAgent,
              onPressed: () => onOpenAgent(id),
            ),
          ],
        ),
      ),
    );
  }
}
