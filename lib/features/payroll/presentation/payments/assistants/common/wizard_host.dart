import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_send.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_access.dart';

/// Ce que les trois assistants partagent : l'étape, l'envoi en cours, le
/// dernier refus, et la sortie avec un résultat.
abstract class PaymentWizardState<T extends StatefulWidget> extends State<T> {
  PayrollPaymentsCubit get cubit;

  int step = 0;
  bool busy = false;
  String? problem;

  /// Le circuit et ses preuves ; un compte qui ne fait que déclarer n'a pas le
  /// choix.
  PayrollApprovalChoice approval = const PayrollApprovalChoice();
  bool _circuitSet = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_circuitSet) return;
    _circuitSet = true;
    if (!rights.canWrite && rights.canDeclare) {
      approval = approval.copyWith(declared: true);
    }
  }

  PayrollRights get rights => PaymentAccess.of(context);

  bool get online => context.read<NetworkStatusCubit>().state;

  PayrollPaymentContext get paymentContext =>
      cubit.state.contextFor(rights, online: online);

  WizardSend get sender => WizardSend(context, cubit, () => paymentContext);

  void goTo(int next) => setState(() {
    step = next;
    problem = null;
  });

  /// Envoie ; un refus reste à l'écran avec la saisie, une écriture ferme
  /// l'assistant.
  Future<void> send(Future<WizardResult> Function() gesture) async {
    if (busy) return;
    setState(() {
      busy = true;
      problem = null;
    });
    final result = await gesture();
    if (!mounted) return;
    if (result.isWritten) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      busy = false;
      problem = result.message;
    });
  }
}
