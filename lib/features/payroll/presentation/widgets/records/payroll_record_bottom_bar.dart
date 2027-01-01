import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_agent_month_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/ledger/payroll_ledger_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sur téléphone, le geste du mois affiché reste sous le pouce : les éléments
/// variables d'un brouillon, ou le reste à verser d'un mois validé. Rien
/// ailleurs, ni pour un compte qui ne fait que lire.
class PayrollRecordBottomBar extends StatelessWidget {
  final String agentId;

  const PayrollRecordBottomBar({super.key, required this.agentId});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= AppBreakpoints.dataTableCardsMax ||
        !PermissionGate.allows(context, kPayrollWriteAccess.requires)) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<PayrollCubit, PayrollState>(
      buildWhen: (previous, current) =>
          previous.copyWith(notice: current.notice) != current,
      builder: (context, state) {
        if (state.load != PayrollLoad.ready) return const SizedBox.shrink();
        final month = PayrollRecordView.shownOf(
          state,
          PayrollRecordView.situationOf(state, agentId),
        );
        if (month == null) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final line = month.line;
        final remaining = month.remainingInCents;
        String money(int cents) => PayrollLabels.money(cents, line.currency);
        if (month.view.isEditable) {
          return _bar(
            '${l10n.payrollRecordNetMonth} · ${money(line.netInCents)}',
            KubaButton(
              label: l10n.payrollVarsTitle,
              icon: Icons.edit_outlined,
              onPressed: () =>
                  PayrollLedgerActions(context).editVariables(line),
            ),
          );
        }
        if (!month.view.canPay || remaining <= 0) {
          return const SizedBox.shrink();
        }
        return _bar(
          '${l10n.payrollRecordToReceive} · ${money(remaining)}',
          KubaButton(
            label: l10n.payrollDebtPay,
            icon: Icons.payments_outlined,
            onPressed: () => PayrollAgentMonthActions.pay(context, month),
          ),
        );
      },
    );
  }

  Widget _bar(String text, Widget action) => ColoredBox(
    color: AppColors.bleuProfond,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOn,
                  ),
                ),
              ),
              Flexible(child: action),
            ],
          ),
        ),
      ),
    ),
  );
}
