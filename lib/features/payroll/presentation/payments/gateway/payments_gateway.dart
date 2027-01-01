import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';

/// Ouvre les paiements de la Paie à un écran des Dépenses : un seul paiement,
/// deux portes. Sans `hr.pay.read`, rien n'est lu et rien ne se montre.
class PaymentsGateway extends StatelessWidget {
  final Widget child;

  const PaymentsGateway({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<PayrollPaymentsCubit>() ||
        !PermissionGate.allowsAccess(context, kPayrollReadAccess)) {
      return child;
    }
    return BlocProvider<PayrollPaymentsCubit>(
      create: (_) => getIt<PayrollPaymentsCubit>()..load(),
      child: _CashReader(child: child),
    );
  }

  /// Les paiements ouverts à cet écran ; `null` : le compte ne les lit pas.
  static PayrollPaymentsCubit? of(BuildContext context) {
    try {
      return context.read<PayrollPaymentsCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}

/// Lit le solde des caisses quand le réseau est là : la fenêtre de versement
/// avertit si les espèces manquent.
class _CashReader extends StatefulWidget {
  final Widget child;

  const _CashReader({required this.child});

  @override
  State<_CashReader> createState() => _CashReaderState();
}

class _CashReaderState extends State<_CashReader> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _read(context.read<NetworkStatusCubit>().state);
  }

  void _read(bool online) => unawaited(
    context.read<PayrollPaymentsCubit>().readCash(
      allowed:
          online && PermissionGate.allows(context, const [Perm.treasuryRead]),
    ),
  );

  @override
  Widget build(BuildContext context) => BlocListener<NetworkStatusCubit, bool>(
    listener: (_, online) => _read(online),
    child: widget.child,
  );
}
