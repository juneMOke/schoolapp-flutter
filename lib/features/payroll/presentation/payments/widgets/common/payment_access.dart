import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';

/// Les droits de la Paie du compte connecté.
abstract final class PaymentAccess {
  static PayrollRights of(BuildContext context) => PayrollRights(
    canRead: PermissionGate.allowsAccess(context, kPayrollReadAccess),
    canWrite: PermissionGate.allowsAccess(context, kPayrollWriteAccess),
    canManage: PermissionGate.allowsAccess(context, kPayrollManageAccess),
    canDeclare: PermissionGate.allowsAccess(context, kPayrollDeclareAccess),
  );
}
