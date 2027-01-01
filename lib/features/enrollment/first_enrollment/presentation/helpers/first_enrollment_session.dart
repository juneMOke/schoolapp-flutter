import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';

/// Ce que la liste garde pour la session, hors de l'adresse (v2.2) : la
/// taille de page (R17) et « Masquer les désactivés » (R16). En mémoire
/// seulement : un redémarrage de l'application revient aux défauts.
abstract final class FirstEnrollmentSession {
  static int _pageSize = FirstEnrollmentQuery.defaultPageSize;
  static bool _hideDeactivated = false;

  /// [query] (venue de l'adresse ou d'un lancement) avec les réglages de la
  /// session.
  static FirstEnrollmentQuery apply(FirstEnrollmentQuery query) =>
      query.copyWith(pageSize: _pageSize, hideDeactivated: _hideDeactivated);

  /// Retient les réglages de [query] pour la suite de la session.
  static void remember(FirstEnrollmentQuery query) {
    if (FirstEnrollmentQuery.pageSizes.contains(query.pageSize)) {
      _pageSize = query.pageSize;
    }
    _hideDeactivated = query.hideDeactivated;
  }

  @visibleForTesting
  static void reset() {
    _pageSize = FirstEnrollmentQuery.defaultPageSize;
    _hideDeactivated = false;
  }
}
