import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_alert.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_hero.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_query.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrears_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_accounts_host.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_filter_bar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// RH · Paie ▸ Arriérés (v2) : ce que l'école doit encore à ses agents, chaque
/// montant rattaché à son mois d'origine. Lecture 100 % locale ; rien ne se
/// verse ici.
class PayrollArrearsScreen extends StatefulWidget {
  const PayrollArrearsScreen({super.key});

  @override
  State<PayrollArrearsScreen> createState() => _PayrollArrearsScreenState();
}

class _PayrollArrearsScreenState extends State<PayrollArrearsScreen> {
  PayrollArrearsQuery _query = const PayrollArrearsQuery();

  void _ask(PayrollArrearsQuery query) => setState(() => _query = query);

  @override
  Widget build(BuildContext context) => AppPageBackground(
    width: PageContentWidth.wide,
    child: LocationParamsSync(
      current: {
        AppRoutesNames.hrPayrollFilterParam: _query.filter.wire,
        AppRoutesNames.hrPayrollAgentParam: _query.staffMemberId,
      },
      onLocation: (values) => _ask(
        _query.copyWith(
          filter: PayrollArrearsFilter.fromWire(
            values[AppRoutesNames.hrPayrollFilterParam],
          ),
          staffMemberId: () => values[AppRoutesNames.hrPayrollAgentParam],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => PayrollAccountsHost(
          loading: (context) =>
              _framed(box.maxWidth, const EteeloListSkeleton(rowCount: 8)),
          failed: (context, failure) => _framed(
            box.maxWidth,
            StaffResultsErrorState(
              failure: failure,
              onRetry: () => unawaited(PayrollAccountsHost.reload(context)),
            ),
          ),
          builder: (context, state, payments) =>
              _ready(context, state, payments, box.maxWidth),
        ),
      ),
    ),
  );

  Widget _framed(double width, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      PayrollArrearsHero(width: width),
      child,
    ],
  );

  Widget _ready(
    BuildContext context,
    PayrollState state,
    PayrollPaymentContext payments,
    double width,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final register = PayrollDebtRegister.of(
      payments.ledger,
      currentMonth: state.currentMonth,
    );
    final canWrite = payments.rights.canWrite;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PayrollArrearsHero(
          width: width,
          register: register,
          filter: _query.filter,
          canCreate: canWrite || payments.rights.canDeclare,
          onFilter: (filter) => _ask(_query.copyWith(filter: filter)),
        ),
        if (!state.snapshot.hasEverSynced)
          EteeloNotice.warning(l10n.payrollNotYetSynced),
        if (register.isEmpty)
          EteeloEmptyResult(
            label: l10n.payrollArrearsEmpty,
            description: l10n.payrollDebtEmptyHint,
            medallionIcon: Icons.task_alt,
            fullWidthCard: true,
          )
        else ...[
          PayrollArrearsAlert(register: register, canPay: canWrite),
          _filters(l10n, state, register),
          _list(context, l10n, state, payments, register),
        ],
        PayrollManualArrearsCard(payments: payments),
      ],
    );
  }

  Widget _filters(
    AppLocalizations l10n,
    PayrollState state,
    PayrollDebtRegister register,
  ) {
    final agent = _query.staffMemberId;
    return PayrollFilterBar<PayrollArrearsFilter>(
      filterLabel: l10n.payrollDebtFilter,
      selected: _query.filter,
      onSelected: (filter) => _ask(_query.copyWith(filter: filter)),
      text: _query.text,
      onText: (text) => _ask(_query.copyWith(text: text)),
      options: [
        for (final (filter, label, dot) in [
          (PayrollArrearsFilter.all, l10n.payrollFilterAll, null),
          (
            PayrollArrearsFilter.deferred,
            l10n.payrollDebtFilterDeferred,
            AppColors.gestureWarn,
          ),
          (
            PayrollArrearsFilter.unpaid,
            l10n.payrollArrearsFilterUnpaid,
            AppColors.error,
          ),
          (
            PayrollArrearsFilter.prioritized,
            l10n.payrollArrearsFilterPriority,
            AppColors.terreCuite,
          ),
          (
            PayrollArrearsFilter.manual,
            l10n.payrollDebtManual,
            AppColors.finDashMm,
          ),
        ])
          (
            value: filter,
            label: label,
            dot: dot,
            count: register.debtors.where(filter.keeps).length,
          ),
      ],
      chips: [
        if (agent != null)
          ResultsFilterChip(
            label: state.snapshot.member(agent)?.fullName ?? agent,
            clearLabel: l10n.hrDashClearChip,
            onClear: () => _ask(_query.copyWith(staffMemberId: () => null)),
          ),
      ],
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    PayrollState state,
    PayrollPaymentContext payments,
    PayrollDebtRegister register,
  ) {
    final debtors = _query.apply(register.debtors, state.snapshot);
    if (debtors.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.payrollDebtNoMatch,
        medallionIcon: Icons.search_rounded,
        fullWidthCard: true,
        primaryAction: EteeloButton.secondary(
          label: l10n.payrollShowAll,
          onPressed: () => _ask(const PayrollArrearsQuery()),
          fullWidth: false,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        PayrollArrearsTable(
          register: register,
          debtors: debtors,
          question: _query,
          canPay: payments.rights.canWrite,
          // Le détail montre toutes les dettes de l'agent, filtre ou pas.
          onOpen: (debtor) => PayrollArrearsActions(
            context,
            payments,
          ).open(register.debtor(debtor.staffMemberId) ?? debtor),
          onPay: (debtor) =>
              PayrollArrearsActions.pay(context, debtor.staffMemberId),
        ),
        Text(
          l10n.payrollDebtFootnote,
          textAlign: TextAlign.end,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    );
  }
}
