import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// « NOM POST-NOM Prénom », la règle commune d'affichage, pour un agent.
extension StaffDisplayName on StaffMember {
  String get displayName => PersonNameFormat.full(
    lastName: lastName,
    surname: middleName,
    firstName: firstName,
  );
}
