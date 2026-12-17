import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';

/// L'adresse du dossier v2 (Q2) : celle du détail d'une inscription,
/// `/enrollments/detail/:id`, marquée `?vue=dossier`. Tout tient dans
/// l'adresse (un rafraîchissement perd `extra`) ; `?section=` dira la
/// section ouverte en modification (lot suivant).
abstract final class DossierRoute {
  static const String viewParameter = 'vue';
  static const String viewValue = 'dossier';
  static const String sectionParameter = 'section';

  static String location(String enrollmentId, {DossierSection? section}) => Uri(
    path: '${EnrollmentConstants.enrollmentDetailRoute}/$enrollmentId',
    queryParameters: {
      viewParameter: viewValue,
      if (section != null) sectionParameter: section.name,
    },
  ).toString();

  /// L'adresse demande-t-elle le dossier v2 ?
  static bool matches(Map<String, String> query) =>
      query[viewParameter] == viewValue;

  static DossierSection? sectionOf(Map<String, String> query) {
    final name = query[sectionParameter];
    for (final s in DossierSection.values) {
      if (s.name == name) return s;
    }
    return null;
  }
}
