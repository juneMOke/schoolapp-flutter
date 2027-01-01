import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_payout_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_variables.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_calc_view.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_variables_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_content.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les fenêtres de l'étape « Calcul » : le détail d'un net, et ses éléments
/// variables — les mêmes que ceux du livre du mois.
class SalariesCalc {
  final BuildContext context;
  final PayrollPaymentsCubit cubit;

  const SalariesCalc(this.context, this.cubit);

  PayrollMonthView _view(String month) => PayrollLedger.monthView(
    cubit.state.snapshot,
    month,
    book: cubit.state.book,
  );

  Future<void> showDetail(PayrollLine line) {
    final view = _view(line.month);
    return showKubaPopin<void>(
      context,
      Builder(
        builder: (context) => KubaPopin(
          overtitle:
              '${AppLocalizations.of(context)!.payrollWizardStepCalc} · '
              '${PayrollPaymentLabels.month(context, line.month)}',
          title: cubit.state.nameOf(line.staffMemberId),
          width: AppDimensions.payDisburseWidth,
          body: KubaPopinCard(
            child: PayrollCalcView(
              content: PayrollPayslipContent.of(
                context,
                snapshot: cubit.state.snapshot,
                view: view,
                line: line,
              ),
              month: PayrollAgentMonth(view: view, line: line),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> editVariables(PayrollLine line) async {
    final l10n = AppLocalizations.of(context)!;
    final snapshot = cubit.state.snapshot;
    final month = line.month;
    final staff = line.staffMemberId;
    final name = cubit.state.nameOf(staff);
    final result = await PayrollVariablesDialog.show(
      context,
      PayrollVariablesDialog(
        name: name,
        line: line,
        settings: snapshot.settings,
        monthRate:
            snapshot.payoutPolicies[month]?.ratePercent ??
            PayrollPayoutPolicy.full,
        current:
            snapshot.variables[month]?[staff] ??
            PayrollVariables(staffMemberId: staff),
        deductionTypes: snapshot.deductionTypes,
        entries: snapshot.deductions[month]?[staff] ?? const [],
        preview: (variables, entries) => PayrollLedger.previewLine(
          snapshot,
          month,
          variables,
          entries: entries,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    final view = _view(month);
    final deductions = cubit.month.deductions;
    final notice = result.entries.isEmpty || deductions == null
        ? await cubit.month.saveVariables(view, result.variables, name: name)
        : await deductions.saveEntries(
            view,
            result.variables,
            result.entries,
            catalog: snapshot.deductionTypes,
            name: name,
          );
    if (!context.mounted) return;
    notifyPayrollLocalWrite(context);
    await cubit.refresh();
    if (!context.mounted) return;
    if (notice.kind == PayrollNoticeKind.variablesSaved) {
      AppSnackBar.showSuccess(context, l10n.payrollWizardVariablesSaved);
      return;
    }
    final rule = notice.rule;
    AppSnackBar.showError(
      context,
      rule == null
          ? l10n.payrollPaymentsFailed
          : PayrollLabels.rule(l10n, rule),
    );
  }
}
