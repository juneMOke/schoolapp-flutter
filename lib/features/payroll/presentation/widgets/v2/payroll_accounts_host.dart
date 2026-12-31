import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_online.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_notices.dart';

/// Croise la paie et les paiements pour un écran : relit les seconds quand la
/// première a été relue, et ne rend [builder] qu'une fois les deux lus.
class PayrollAccountsHost extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    PayrollState state,
    PayrollPaymentContext payments,
  )
  builder;
  final WidgetBuilder loading;
  final Widget Function(BuildContext context, Failure? failure) failed;

  const PayrollAccountsHost({
    super.key,
    required this.builder,
    required this.loading,
    required this.failed,
  });

  static PayrollRights rightsOf(BuildContext context) => PayrollRights(
    canRead: PermissionGate.allowsAccess(context, kPayrollReadAccess),
    canWrite: PermissionGate.allowsAccess(context, kPayrollWriteAccess),
    canManage: PermissionGate.allowsAccess(context, kPayrollManageAccess),
    canDeclare: PermissionGate.allowsAccess(context, kPayrollDeclareAccess),
  );

  /// Relit tout : l'écran d'erreur, et la fin d'un geste.
  static Future<void> reload(BuildContext context) =>
      context.read<PayrollCubit>().load();

  @override
  State<PayrollAccountsHost> createState() => _PayrollAccountsHostState();
}

class _PayrollAccountsHostState extends State<PayrollAccountsHost> {
  @override
  void initState() {
    super.initState();
    // La paie a pu être lue avant que cet écran n'écoute.
    if (context.read<PayrollCubit>().state.load == PayrollLoad.ready) {
      unawaited(context.read<PayrollBookCubit>().refresh());
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<PayrollCubit, PayrollState>(
        listenWhen: (previous, current) =>
            current.load == PayrollLoad.ready &&
            (previous.load != current.load ||
                !identical(previous.snapshot, current.snapshot)),
        listener: (context, _) =>
            unawaited(context.read<PayrollBookCubit>().refresh()),
      ),
      BlocListener<PayrollCubit, PayrollState>(
        listenWhen: (previous, current) =>
            current.notice != null && previous.notice != current.notice,
        listener: (context, state) => showPayrollNotice(
          context,
          state.notice!,
          monthLabel: PayrollLabels.month(context, state.month),
        ),
      ),
    ],
    child: BlocBuilder<PayrollCubit, PayrollState>(
      buildWhen: (previous, current) =>
          previous.copyWith(notice: current.notice) != current,
      builder: (context, state) =>
          BlocBuilder<PayrollBookCubit, PayrollBookState>(
            builder: (context, payments) {
              if (state.load == PayrollLoad.failure) {
                return widget.failed(context, state.failure);
              }
              final book = payments.book;
              if (book == null && payments.failure != null) {
                return widget.failed(context, payments.failure);
              }
              if (state.load == PayrollLoad.loading || book == null) {
                return widget.loading(context);
              }
              return PermissionAware(
                builder: (context) => HrPresenceOnline(
                  builder: (context, online) => widget.builder(
                    context,
                    state,
                    PayrollPaymentContext(
                      ledger: PayrollPaymentLedger(state.snapshot, book),
                      rights: PayrollAccountsHost.rightsOf(context),
                      online: online,
                    ),
                  ),
                ),
              );
            },
          ),
    ),
  );
}
