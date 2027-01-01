import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

/// Ce que la page offre : la caisse reçoit et compte ; la Direction, elle,
/// justifie les écarts, pose le stock de départ, fixe les prix et tient le
/// catalogue (Q1).
class BoutiqueStockRights {
  final bool canReceive;
  final bool canAdjust;
  final bool canManage;

  const BoutiqueStockRights({
    required this.canReceive,
    required this.canAdjust,
    required this.canManage,
  });

  factory BoutiqueStockRights.of(BuildContext context) {
    final writes = !SessionWriteGate.blocksWritesOf(context);
    return BoutiqueStockRights(
      canReceive:
          writes &&
          PermissionGate.allowsAccess(context, kBoutiqueStockWriteAccess),
      canAdjust:
          writes &&
          PermissionGate.allowsAccess(context, kBoutiqueStockAdjustAccess),
      canManage:
          writes &&
          PermissionGate.allowsAccess(context, kBoutiqueCatalogWriteAccess),
    );
  }
}
