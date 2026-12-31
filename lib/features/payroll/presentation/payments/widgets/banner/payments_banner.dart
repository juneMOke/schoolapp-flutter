import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_split_wrap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/banner/payments_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la liste (R1, R2) : la période, les trois assistants pour qui
/// en a le droit (U14), et les tuiles.
class PaymentsBanner extends StatelessWidget {
  final PayrollPaymentsState state;
  final PayrollPaymentsCubit cubit;
  final double width;

  /// Le compte prépare ou déclare.
  final bool canCreate;

  const PaymentsBanner({
    super.key,
    required this.state,
    required this.cubit,
    required this.width,
    required this.canCreate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HrPresenceBanner(
      eyebrow: l10n.payrollPaymentsEyebrow,
      title: l10n.payrollPaymentsTitle,
      intro: l10n.payrollPaymentsIntro,
      width: width,
      ledger: true,
      actions: [
        HrPresenceNetworkPill(
          pending: state.pendingCount,
          failed: state.toRegularize.length,
        ),
      ],
      children: [
        if (state.isReady)
          canCreate
              ? ExpenseSplitWrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  start: _Period(state: state, onMonth: cubit.setMonth),
                  end: _actions(l10n),
                )
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Period(state: state, onMonth: cubit.setMonth),
                ),
        if (state.isReady)
          PaymentsTiles(state: state, cubit: cubit, width: width),
      ],
    );
  }

  Widget _actions(AppLocalizations l10n) {
    void open(PayrollAssistant kind) =>
        cubit.openAssistant(PayrollAssistantRequest(kind));
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.end,
      children: [
        KubaBannerAction(
          label: l10n.payrollPaymentsNewArrear,
          icon: Icons.add_rounded,
          onPressed: () => open(PayrollAssistant.manualArrear),
        ),
        KubaBannerAction(
          label: l10n.payrollPaymentsPayArrears,
          icon: Icons.schedule_rounded,
          onPressed: () => open(PayrollAssistant.arrears),
        ),
        PageActionShortcut(
          action: PageAction.create,
          onInvoke: () => open(PayrollAssistant.salaries),
          child: KubaBannerAction(
            label: l10n.payrollPaymentsPaySalaries,
            icon: Icons.add_rounded,
            primary: true,
            onPressed: () => open(PayrollAssistant.salaries),
          ),
        ),
      ],
    );
  }
}

/// « Toutes les périodes », ou un mois : posé sur le bandeau sombre.
class _Period extends StatelessWidget {
  final PayrollPaymentsState state;
  final ValueChanged<String?> onMonth;

  const _Period({required this.state, required this.onMonth});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = state.question.month;
    final months = {
      ...state.overview.months,
      state.currentMonth,
      ...state.snapshot.headers.keys,
      ?month,
    }.toList()..sort((a, b) => b.compareTo(a));
    final label = month == null
        ? l10n.payrollPaymentsAllPeriods
        : PayrollPaymentLabels.monthTitle(context, month);
    return MenuAnchor(
      style: const MenuStyle(
        maximumSize: WidgetStatePropertyAll(
          Size(
            AppDimensions.payPeriodWidth,
            AppDimensions.clsDashInactiveListMax,
          ),
        ),
      ),
      menuChildren: [
        for (final value in [null, ...months])
          MenuItemButton(
            onPressed: () => onMonth(value),
            leadingIcon: Icon(
              value == month ? Icons.check_rounded : null,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.bleuArdoise,
            ),
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(
                  AppDimensions.payPeriodWidth,
                  AppDimensions.minTouchTarget,
                ),
              ),
            ),
            child: Text(
              value == null
                  ? l10n.payrollPaymentsAllPeriods
                  : PayrollPaymentLabels.monthTitle(context, value),
            ),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        button: true,
        label: '${l10n.payrollPaymentsPeriod} : $label',
        excludeSemantics: true,
        onTap: menu.open,
        child: KubaBannerAction(
          label: label,
          icon: Icons.calendar_month_outlined,
          iconColor: AppColors.orDoux,
          corners: AppRadius.brMd,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );
  }
}
