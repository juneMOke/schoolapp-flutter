import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';

/// Le nom d'un élève tel que la saisie l'écrit : « NOM POST-NOM Prénom ».
extension CoteEleveName on CoteEleve {
  String get displayName => PersonNameFormat.full(
    lastName: lastName,
    surname: middleName,
    firstName: firstName,
  );
}
