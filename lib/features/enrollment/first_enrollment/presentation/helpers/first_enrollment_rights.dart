import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

/// Ce que l'écran offre selon les droits (U7). Lu au rendu ; la page se
/// reconstruit quand les droits ou le mode de session changent.
class FirstEnrollmentRights {
  /// Nouvelle inscription, Reprendre (`enrollment.write` + `editique.write`,
  /// hors session gelée).
  final bool canEnroll;

  /// Désactiver (`enrollment.suspend`).
  final bool canSuspend;

  /// Imprimer les fiches (`editique.write`).
  final bool canPrint;

  /// Frais, tri « Reste dû », montants Par classe (`finance.charge.read`).
  final bool seesFees;

  const FirstEnrollmentRights({
    required this.canEnroll,
    required this.canSuspend,
    required this.canPrint,
    required this.seesFees,
  });

  static const FirstEnrollmentRights all = FirstEnrollmentRights(
    canEnroll: true,
    canSuspend: true,
    canPrint: true,
    seesFees: true,
  );

  factory FirstEnrollmentRights.of(BuildContext context) {
    final frozen = SessionWriteGate.blocksWritesOf(context);
    return FirstEnrollmentRights(
      canEnroll:
          !frozen &&
          PermissionGate.allowsAccess(context, kEnrollmentSubmitAccess),
      canSuspend:
          !frozen &&
          PermissionGate.allowsAccess(context, kEnrollmentSuspendAccess),
      canPrint: PermissionGate.allows(context, const [Perm.editiqueWrite]),
      seesFees: PermissionGate.allows(context, const [Perm.financeChargeRead]),
    );
  }
}
