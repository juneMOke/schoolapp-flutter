import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_frame.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_signature_sheet_button.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_agent_dialog.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_flow_dialog.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_order_dialog.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_pay_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de Dépenses salariales : ouvrir un ordre, un agent, une sortie,
/// et verser. Les fenêtres s'empilent : on revient à l'ordre après chaque
/// versement.
class SalariesActions {
  final BuildContext context;
  final SalariesCubit cubit;
  final bool canPay;

  /// Lu à la construction : une fenêtre peut survivre à la page.
  final NetworkStatusCubit network;

  const SalariesActions(
    this.context,
    this.cubit, {
    required this.canPay,
    required this.network,
  });

  Future<void> openOrder(SalaryOrder order) async {
    var batchPaid = <String>{};
    var closed = false;
    await _show<void>(
      (dialog) => SalaryOrderDialog(
        month: order.month,
        canPay: canPay && cubit.state.view.paysDirectly(order),
        onPay: (order, agent) => pay(order, agent),
        onOpenAgent: (order, agent) => openAgent(agent.id, month: order.month),
        onPayBatch: (batch, reference) async {
          final outcome = await cubit.payBatch(batch, reference);
          if (outcome.paid.isNotEmpty) {
            batchPaid = {for (final agent in outcome.paid) agent.id};
            _notify();
            // Fermé pendant l'écriture : la vue se relit quand même, sinon le
            // lot se reproposerait sur les mêmes agents.
            if (closed) {
              final paid = batchPaid;
              batchPaid = {};
              await _settle(paid);
            }
          }
          return outcome;
        },
        onBatchShown: () {
          final paid = batchPaid;
          batchPaid = {};
          _settle(paid);
        },
        onSheet: _sheetLoader(order.month),
        onLedger: () {
          Navigator.of(dialog).pop();
          openLedger();
        },
      ),
    );
    closed = true;
    // Fermé pendant le tampon : la page se met à jour quand même.
    if (batchPaid.isNotEmpty) _settle(batchPaid);
  }

  /// L'émargement, sous `hr.pay.read` — le droit même de cette page.
  SalarySheetLoader? _sheetLoader(String month) {
    final di = GetIt.instance;
    if (!di.isRegistered<SalarySignatureSheetSource>()) return null;
    return (amount) => guardOnline(
      () => di<SalarySignatureSheetSource>().sheet(month, amount),
    );
  }

  Future<void> pay(SalaryOrder order, SalaryAgent agent) async {
    var paid = false;
    await _show<bool>(
      (dialog) => SalaryPayDialog(
        order: order,
        agent: agent,
        onPay: (draft) async {
          final result = await cubit.pay(order, draft);
          return result.fold(_messageOf, (_) {
            paid = true;
            _notify();
            return null;
          });
        },
      ),
    );
    if (paid) _settle({agent.id});
  }

  void openAgent(String staffMemberId, {String? month}) {
    final state = cubit.state;
    final order = month == null ? null : state.view.order(month);
    final agent = order?.agents.where((a) => a.id == staffMemberId).firstOrNull;
    _show<void>(
      (dialog) => SalaryAgentDialog(
        view: state.view,
        snapshot: state.snapshot,
        staffMemberId: staffMemberId,
        month: month,
        onPay:
            canPay &&
                order != null &&
                state.view.paysDirectly(order) &&
                agent != null
            ? () {
                Navigator.of(dialog).pop();
                pay(order, agent);
              }
            : null,
      ),
    );
  }

  void openFlow(SalaryFlow flow) {
    final state = cubit.state;
    final batchId = flow.disbursement?.batchId;
    _show<void>(
      (dialog) => SalaryFlowDialog(
        flow: flow,
        member: state.snapshot.member(flow.staffMemberId),
        batchSize: batchId == null
            ? 1
            : state.view.flows
                  .where((f) => f.disbursement?.batchId == batchId)
                  .length,
        onAgent: () {
          Navigator.of(dialog).pop();
          openAgent(flow.staffMemberId, month: flow.disbursement?.month);
        },
      ),
    );
  }

  /// R.H. · Paie : le menu quand la coquille est là, sinon son adresse.
  void openLedger() {
    NavigationBloc? navigation;
    try {
      navigation = context.read<NavigationBloc>();
    } on ProviderNotFoundException {
      navigation = null;
    }
    if (navigation != null) {
      navigation.add(
        SubMenuItemSelected(
          menuId: MenuConstants.hrPayrollMenuId,
          subMenuId: MenuConstants.hrPayrollId,
          title: AppLocalizations.of(context)!.depSalLedger,
        ),
      );
      return;
    }
    GoRouter.maybeOf(
      context,
    )?.go('/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollId}');
  }

  void _notify() {
    if (context.mounted) notifyPayrollLocalWrite(context);
  }

  String _messageOf(Failure failure) {
    final l10n = AppLocalizations.of(context)!;
    return failure is PayrollRuleFailure
        ? PayrollLabels.rule(l10n, failure.rule)
        : l10n.depSalPayFailed;
  }

  Future<void> _settle(Set<String> paid) async {
    if (cubit.isClosed) return;
    await cubit.settle(paid);
    if (!context.mounted) return;
    await Future<void>.delayed(
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.confirm,
    );
    cubit.unlight();
  }

  Future<T?> _show<T>(WidgetBuilder builder) => showExpenseDialog<T>(
    context: context,
    builder: (dialog) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: network),
      ],
      child: TightTextTheme(child: Builder(builder: builder)),
    ),
  );
}
