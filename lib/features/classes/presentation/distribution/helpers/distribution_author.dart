import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';

/// Qui fait le geste : la session ouverte.
MovementAuthor distributionAuthor(BuildContext context) {
  final user = PermissionGate.maybeBlocOf(context)?.state.user;
  if (user == null) return (name: null, role: null);
  final name = PersonNameFormat.full(
    lastName: user.lastName,
    firstName: user.firstName,
  );
  return (
    name: name.isEmpty ? null : name,
    role: user.role.isEmpty ? null : user.role,
  );
}
