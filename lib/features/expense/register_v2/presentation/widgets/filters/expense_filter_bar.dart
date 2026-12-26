import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_status_visuals.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/filters/expense_filter_menu.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/filters/expense_types_menu.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : la recherche, Types, Statut, Visa et « {n} lignes · décaissé … ».
class ExpenseFilterBar extends StatelessWidget {
  final ExpenseRegisterV2State state;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<ExpenseRegisterFilter> onFilter;

  const ExpenseFilterBar({
    super.key,
    required this.state,
    required this.controller,
    required this.focusNode,
    required this.onFilter,
  });

  static Color _visaDot(ExpenseVisaFilter visa) => switch (visa) {
    ExpenseVisaFilter.declared => AppColors.bleuArdoise,
    ExpenseVisaFilter.toVisa => AppColors.feeStatusPartial,
    ExpenseVisaFilter.visaed => AppColors.feeStatusPaid,
    ExpenseVisaFilter.flagged => AppColors.feeStatusDue,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filter = state.filter;
    final view = state.view;
    final status = filter.status;
    final visa = filter.visa;
    final menus = [
      ExpenseTypesMenu(
        types: [
          for (final type in state.snapshot.types)
            if (type.active ||
                (view.countByType[type.id] ?? 0) > 0 ||
                filter.typeIds.contains(type.id))
              type,
        ],
        counts: view.countByType,
        filter: filter,
        onChanged: onFilter,
      ),
      ExpenseFilterMenu(
        icon: Icons.check_circle_outline,
        label: status == null
            ? l10n.depRegFilterStatus
            : expenseStatusLabel(l10n, status),
        dot: status == null ? null : expenseStatusVisuals(status).color,
        active: status != null,
        children: [
          ExpenseFilterOption(
            label: l10n.depRegAllStatuses,
            count: view.periodCount,
            selected: status == null,
            onTap: () => onFilter(filter.withStatus(null)),
          ),
          for (final s in ExpenseRegisterLabels.statuses)
            ExpenseFilterOption(
              label: expenseStatusLabel(l10n, s),
              dot: expenseStatusVisuals(s).color,
              count: view.countByStatus[s] ?? 0,
              selected: status == s,
              onTap: () => onFilter(filter.withStatus(s)),
            ),
        ],
      ),
      ExpenseFilterMenu(
        icon: Icons.approval_outlined,
        label: visa == null
            ? l10n.depRegFilterVisa
            : ExpenseRegisterLabels.visa(l10n, visa),
        dot: visa == null ? null : _visaDot(visa),
        active: visa != null,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              l10n.depRegVisaHead,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
          ExpenseFilterOption(
            label: l10n.depRegVisaAll,
            selected: visa == null,
            onTap: () => onFilter(filter.withVisa(null)),
          ),
          for (final v in ExpenseVisaFilter.values)
            ExpenseFilterOption(
              label: ExpenseRegisterLabels.visa(l10n, v),
              dot: _visaDot(v),
              count: view.countByVisa[v] ?? 0,
              selected: visa == v,
              onTap: () => onFilter(filter.withVisa(v)),
            ),
        ],
      ),
    ];
    final summary = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.depRegLines(view.count),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text:
                ' · ${l10n.depRegLinesDisbursed(ExpenseRegisterLabels.tallies(view.disbursed))}',
          ),
        ],
      ),
      textAlign: TextAlign.end,
      style: AppTypography.depControl.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w400,
      ),
    );
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.tight,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = !ExpenseLayout.isNarrow(context);
            final row = box.maxWidth >= AppDimensions.depFilterRow;
            final field = EteeloSearchField(
              controller: controller,
              focusNode: focusNode,
              radius: AppRadius.brMd,
              height: AppDimensions.depSearchHeight,
              hint: wide ? l10n.depRegSearchHint : l10n.depRegSearchHintShort,
              clearLabel: l10n.depRegSearchClear,
              onChanged: (text) => onFilter(state.filter.withText(text)),
            );
            const gap = SizedBox(width: AppSpacing.sm);
            Widget bounded(Widget menu) => ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.depFilterMenuMax,
              ),
              child: menu,
            );
            if (box.maxWidth < AppDimensions.depHeroBeside) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field,
                  Wrap(spacing: AppSpacing.sm, children: menus),
                ],
              );
            }
            if (!row) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: field),
                      for (final menu in menus.take(2)) ...[gap, bounded(menu)],
                    ],
                  ),
                  menus.last,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: field),
                for (final menu in menus) ...[gap, bounded(menu)],
                // Étroit, la maquette se passe du compte.
                if (wide) ...[
                  gap,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth / 3),
                    child: summary,
                  ),
                  gap,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
