import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_flows_filters.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_day_header_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_flow_row.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Décaissements » : les filtres (R7), puis les jours.
class SalaryFlowsTab extends StatelessWidget {
  final SalariesState state;
  final TextEditingController search;
  final ValueChanged<ExpenseRegisterPeriod> onPeriod;
  final ValueChanged<PayoutMode?> onMode;
  final ValueChanged<SalaryFlowKind?> onKind;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;
  final ValueChanged<SalaryFlow> onOpen;

  const SalaryFlowsTab({
    super.key,
    required this.state,
    required this.search,
    required this.onPeriod,
    required this.onMode,
    required this.onKind,
    required this.onSearch,
    required this.onClear,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final flows = state.flows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalaryFlowsFilters(
          state: state,
          search: search,
          onPeriod: onPeriod,
          onMode: onMode,
          onKind: onKind,
          onSearch: onSearch,
        ),
        const SizedBox(height: AppSpacing.md),
        if (flows.isEmpty)
          EteeloEmptyResult(
            medallionIcon: Icons.payments_outlined,
            label: l10n.depSalEmptyFlowsFor(
              ExpenseRegisterLabels.scope(l10n, state.question.period.scope),
            ),
            description: l10n.depSalEmptyFlowsHint,
            primaryAction: state.question.hasFilter
                ? EteeloButton.secondary(
                    label: l10n.depSalClearFilters,
                    onPressed: onClear,
                    fullWidth: false,
                  )
                : null,
          )
        else
          DecoratedBox(
            decoration: ResultsPanel.decoration(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, day) in SalariesView.daysOf(flows).indexed)
                    EtRiseIn(
                      key: ValueKey(day.day),
                      delay: AppMotion.groupStagger * (i < 8 ? i : 8),
                      duration: AppMotion.emphasis,
                      offset: const Offset(0, AppDimensions.finBillRise),
                      child: _day(context, l10n, day),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _day(BuildContext context, AppLocalizations l10n, SalaryFlowDay day) {
    final full = MaterialLocalizations.of(context).formatFullDate(day.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.depFlowPadH,
            vertical: AppSpacing.sm,
          ),
          decoration: const BoxDecoration(
            color: AppColors.rtbGroupSurface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              ExpenseDateTile(day: day.day),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$full   ',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.financeInk,
                        ),
                      ),
                      TextSpan(
                        text: [
                          l10n.depSalFlowCount(day.flows.length),
                          if (day.cash.isNotEmpty)
                            l10n.depSalFlowDayCash(
                              SalaryLabels.amounts(day.cash),
                            ),
                        ].join(' · '),
                      ),
                    ],
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                SalaryLabels.amounts(day.totals),
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        for (final flow in day.flows)
          SalaryFlowRow(
            key: ValueKey(flow.id),
            flow: flow,
            member: state.snapshot.member(flow.staffMemberId),
            onOpen: () => onOpen(flow),
          ),
      ],
    );
  }
}
