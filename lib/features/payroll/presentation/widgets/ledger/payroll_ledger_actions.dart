import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_payout_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_variables.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_disbursement_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_reason_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_variables_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les enchaînements d'une ligne de paie : ouvrir la modale d'un geste, puis le confier
/// au cubit. Les widgets n'y ont qu'un appel à faire.
class PayrollLedgerActions {
  final BuildContext context;

  const PayrollLedgerActions(this.context);

  PayrollCubit get _cubit => context.read<PayrollCubit>();

  PayrollState get _state => _cubit.state;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  String nameOf(String staffMemberId) =>
      _state.snapshot.member(staffMemberId)?.fullName ?? staffMemberId;

  Future<void> editVariables(PayrollLine line) async {
    final state = _state;
    final view = state.view;
    if (view == null) return;
    final month = view.month;
    final result = await PayrollVariablesDialog.show(
      context,
      PayrollVariablesDialog(
        name: nameOf(line.staffMemberId),
        line: line,
        settings: state.snapshot.settings,
        monthRate:
            state.snapshot.payoutPolicies[month]?.ratePercent ??
            PayrollPayoutPolicy.full,
        current:
            state.snapshot.variables[month]?[line.staffMemberId] ??
            PayrollVariables(staffMemberId: line.staffMemberId),
        deductionTypes: state.snapshot.deductionTypes,
        entries:
            state.snapshot.deductions[month]?[line.staffMemberId] ?? const [],
        preview: (variables, entries) => PayrollLedger.previewLine(
          state.snapshot,
          month,
          variables,
          entries: entries,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    final name = nameOf(line.staffMemberId);
    await _cubit.perform((commands) async {
      final deductions = commands.deductions;
      if (result.entries.isEmpty || deductions == null) {
        return commands.saveVariables(view, result.variables, name: name);
      }
      return deductions.saveEntries(
        view,
        result.variables,
        result.entries,
        catalog: state.snapshot.deductionTypes,
        name: name,
      );
    });
  }

  /// Un versement reçu : son détail ; seul le dernier s'annule, pour que les
  /// versements restent dans l'ordre où l'argent est sorti.
  Future<void> openDisbursement(
    PayrollLine line,
    PayrollDisbursement disbursement, {
    required bool canWrite,
  }) async {
    final view = _state.view;
    if (view == null) return;
    final name = nameOf(line.staffMemberId);
    final last = view.settlementOf(line).last;
    final cancel = await PayrollDisbursementDialog.show(
      context,
      PayrollDisbursementDialog(
        name: name,
        disbursement: disbursement,
        canCancel: canWrite && last?.id == disbursement.id,
      ),
    );
    if (!cancel || !context.mounted) return;
    final reason = await PayrollReasonDialog.show(
      context,
      title: _l10n.payrollPayCancel,
      confirmLabel: _l10n.payrollPayCancel,
      destructive: true,
    );
    if (reason == null || !context.mounted) return;
    await _cubit.perform(
      (commands) => commands.cancelDisbursement(disbursement, reason),
    );
  }
}
