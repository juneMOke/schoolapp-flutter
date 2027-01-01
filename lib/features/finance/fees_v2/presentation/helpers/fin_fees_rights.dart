import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

/// Ce que l'écran offre selon les droits : la lecture vient du sous-menu
/// (`finance.grid.read`) ; écrire demande `finance.grid.write` hors session
/// gelée. Sans lui, la page se lit sans aucun bouton d'écriture (Q1).
class FinFeesRights {
  final bool canWrite;

  /// Les pièces BC / BG : composées par le serveur, sans droit d'éditique
  /// propre au contrat (§1.3) ; la lecture du barème suffit.
  final bool canPrint;

  const FinFeesRights({required this.canWrite, required this.canPrint});

  static const all = FinFeesRights(canWrite: true, canPrint: true);

  factory FinFeesRights.of(BuildContext context) => FinFeesRights(
    canWrite:
        !SessionWriteGate.blocksWritesOf(context) &&
        PermissionGate.allows(context, const [Perm.financeGridWrite]),
    canPrint: PermissionGate.allows(context, const [Perm.financeGridRead]),
  );
}
