import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';

/// Sans les inscriptions, un élève sans classe est inconnu de la tablette : la
/// page ne compte alors personne « à placer ».
bool seesEnrollments(BuildContext context) =>
    PermissionGate.maybeBlocOf(context) == null ||
    PermissionGate.allows(context, const [Perm.enrollmentRead]);

/// Un enseignant lit les classes, pas les inscriptions : l'affichage se limite
/// aux siennes (décision 6).
bool seesOwnClassesOnly(BuildContext context) =>
    PermissionGate.maybeBlocOf(context) != null &&
    !PermissionGate.allows(context, const [Perm.enrollmentRead]) &&
    PermissionGate.allows(context, const [Perm.academicsGradeWrite]);
