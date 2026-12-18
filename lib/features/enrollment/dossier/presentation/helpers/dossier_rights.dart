import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';

/// Ce que le dossier offre selon les droits (Q1 : les droits existants, aucun
/// nouveau). Lu au rendu ; la page se reconstruit quand les droits ou le mode
/// de session changent.
class DossierRights {
  /// Modifier une section, « Modifier le dossier », lignes « À compléter »
  /// (`enrollment.write` seul, hors session gelée).
  final bool canEdit;

  /// Désactiver et réactiver (`enrollment.suspend`).
  final bool canSuspend;

  /// Fiche d'inscription (`editique.write` + `enrollment.read`).
  final bool canPrint;

  /// Changer la classe (G3, `enrollment.level.correct`, hors session gelée).
  final bool canChangeClass;

  /// Prendre la photo (G5, `student.photo.write`, hors session gelée) : le
  /// bandeau « Ajouter une photo » de la fiche.
  final bool canPhoto;

  const DossierRights({
    required this.canEdit,
    required this.canSuspend,
    required this.canPrint,
    this.canChangeClass = false,
    this.canPhoto = false,
  });

  static const DossierRights all = DossierRights(
    canEdit: true,
    canSuspend: true,
    canPrint: true,
    canChangeClass: true,
    canPhoto: true,
  );

  static const DossierRights readOnly = DossierRights(
    canEdit: false,
    canSuspend: false,
    canPrint: false,
  );

  factory DossierRights.of(BuildContext context) {
    final frozen = SessionWriteGate.blocksWritesOf(context);
    return DossierRights(
      canEdit:
          !frozen &&
          PermissionGate.allows(context, const [Perm.enrollmentWrite]),
      canSuspend:
          !frozen &&
          PermissionGate.allows(context, const [Perm.enrollmentSuspend]),
      canPrint: PermissionGate.allows(context, const [
        Perm.editiqueWrite,
        Perm.enrollmentRead,
      ], requiresAll: true),
      canChangeClass:
          !frozen &&
          PermissionGate.allowsAccess(context, kEnrollmentLevelCorrectAccess),
      canPhoto:
          !frozen &&
          PermissionGate.allowsAccess(context, kStudentPhotoWriteAccess),
    );
  }
}
