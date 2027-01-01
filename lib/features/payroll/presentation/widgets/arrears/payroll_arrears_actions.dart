import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_agent_dialog.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le détail des arriérés d'un agent, puis ce qu'on y choisit. Le registre et
/// le dossier d'un agent l'ouvrent pareil.
class PayrollArrearsActions {
  final BuildContext context;
  final PayrollPaymentContext payments;

  const PayrollArrearsActions(this.context, this.payments);

  /// « Payer des arriérés », l'agent déjà choisi : rien ne se verse ici.
  static void pay(BuildContext context, String staffMemberId) =>
      PayrollLinks.go(
        context,
        AppRoutesNames.hrPayrollPayArrearsPath(staffMemberId: staffMemberId),
      );

  Future<void> open(PayrollDebtor debtor, {bool showRecord = true}) async {
    final cubit = context.read<PayrollCubit>();
    final id = debtor.staffMemberId;
    final choice = await PayrollArrearsAgentDialog.show(
      context,
      PayrollArrearsAgentDialog(
        name: payments.ledger.snapshot.member(id)?.fullName ?? id,
        debtor: debtor,
        currentMonth: cubit.state.currentMonth,
        canWrite: payments.rights.canWrite,
        showRecord: showRecord,
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case null:
        return;
      case PayrollArrearsChoice.pay:
        pay(context, id);
      case PayrollArrearsChoice.record:
        PayrollLinks.go(context, AppRoutesNames.hrPayrollRecordPath(id));
      case PayrollArrearsChoice.prioritize:
        await _prioritize(cubit, debtor, true);
      case PayrollArrearsChoice.unprioritize:
        await _prioritize(cubit, debtor, false);
    }
  }

  /// Sur les salaires seulement : un arriéré créé à la main ne passe jamais en
  /// priorité (U12).
  static Future<void> _prioritize(
    PayrollCubit cubit,
    PayrollDebtor debtor,
    bool prioritized,
  ) async {
    for (final arrear in debtor.salaries) {
      if (arrear.prioritized == prioritized) continue;
      await cubit.perform(
        (commands) =>
            commands.setArrearsPriority(arrear, prioritized: prioritized),
      );
      if (cubit.isClosed) return;
    }
  }
}
