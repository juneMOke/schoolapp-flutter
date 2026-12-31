import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/arrears/arrears_wizard.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_send.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/manual/manual_arrear_wizard.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_wizard.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_access.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ouvre l'assistant que l'état demande — un bouton, ou l'adresse — et le
/// referme avec lui : Précédent ferme la fenêtre, la fermer nettoie l'adresse.
class PaymentAssistants extends StatefulWidget {
  final Widget child;

  const PaymentAssistants({super.key, required this.child});

  @override
  State<PaymentAssistants> createState() => _PaymentAssistantsState();
}

class _PaymentAssistantsState extends State<PaymentAssistants> {
  Route<Object?>? _route;

  PayrollPaymentsCubit get _cubit => context.read<PayrollPaymentsCubit>();

  void _follow(PayrollPaymentsState state) {
    final request = state.assistant;
    if (request != null && _route == null && state.isReady) {
      unawaited(_open(request));
    } else if (request == null) {
      final route = _route;
      if (route != null && route.isActive) {
        _route = null;
        Navigator.of(context, rootNavigator: true).removeRoute(route);
      }
    }
  }

  Future<void> _open(PayrollAssistantRequest request) async {
    final rights = PaymentAccess.of(context);
    final cubit = _cubit;
    // La fenêtre s'ouvre hors de la page : elle n'hérite pas de ses cubits.
    final network = context.read<NetworkStatusCubit>();
    if (!rights.canWrite && !rights.canDeclare) {
      cubit.closeAssistant();
      return;
    }
    final result = await showKubaPopin<WizardResult>(
      context,
      Builder(
        builder: (context) {
          _route = ModalRoute.of(context);
          final assistant = switch (request.kind) {
            PayrollAssistant.salaries => SalariesWizard(
              cubit: cubit,
              month: request.month,
              paymentId: request.paymentId,
            ),
            PayrollAssistant.arrears => ArrearsWizard(
              cubit: cubit,
              staffMemberId: request.staffMemberId,
              paymentId: request.paymentId,
            ),
            PayrollAssistant.manualArrear => ManualArrearWizard(
              cubit: cubit,
              staffMemberId: request.staffMemberId,
            ),
          };
          return BlocProvider.value(value: network, child: assistant);
        },
      ),
    );
    _route = null;
    if (cubit.isClosed) return;
    cubit.closeAssistant();
    if (result == null || !mounted) return;
    if (result.warning) {
      AppSnackBar.showWarning(context, result.message);
    } else {
      AppSnackBar.showSuccess(context, result.message);
    }
    if (result.paymentId case final id?) {
      cubit.openPayment(id);
    } else if (request.kind == PayrollAssistant.manualArrear) {
      PayrollLinks.go(context, AppRoutesNames.hrPayrollArrears);
    }
  }

  @override
  void initState() {
    super.initState();
    // Une adresse d'assistant peut être lue avant le premier affichage.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(_cubit.state);
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PayrollPaymentsCubit, PayrollPaymentsState>(
        listenWhen: (a, b) => a.assistant != b.assistant || a.load != b.load,
        listener: (_, state) => _follow(state),
        child: widget.child,
      );
}
